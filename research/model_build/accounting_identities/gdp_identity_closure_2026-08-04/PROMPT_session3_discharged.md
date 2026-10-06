# Handoff prompt — GDP(E)=GDP(P) identity closure, next session

Paste everything below the line into a fresh session.

---

## Context

I'm working on AUSPAC (read `CLAUDE.md` first). The requirement, unchanged: **an identity in
simulation — ΔGDP-E ≡ ΔGDP-P, shock by shock, horizon by horizon.**

**⚠ SCOPE, STATED ONCE AND BINDING: I care about the ACCOUNTING ONLY.**
- Do **not** benchmark against ABS data. That is not the test and never was.
- Do **not** report, optimise for, or worry about `std(yhat_au)`, `std(sd_gap)` levels, variance
  shares, shock `stderr`s, or how volatile anything is. A previous session spent real effort
  measuring a 20% rise in `std(yhat_au)` and it was **irrelevant to the task**. If a change closes
  the accounting and moves a variance, land it and say nothing about the variance.
- The one metric is **scale-free**: `worst_j = max_h |sd_gap_j(h)| / max_h |yhat_au_j(h)|` per
  shock, in %. A shock with a tiny `stderr` and a 90% accounting error is a first-order defect.
  `std(sd_gap)` appears in this prompt only because a diagnostic asserts a pin on it and the pin has
  to be maintained — that is bookkeeping, not a goal.

Prior work is in `research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/` (note `research/` is gitignored, so it
is on disk only):

- **`SPEC.md`** — the implementation record. §4m–§4t are the last session.
- `ROOT_DISPLACEMENT_RULING.md` — register §1.-4, discharged and adjudicated.
- `PREV_SESSION_PROMPT_discharged.md` — the previous handoff, all tasks done.
- The measurement harnesses listed under "Tools you already have" below. **Read that section before
  writing any new measurement code** — the expensive parts are built.

**Nothing is committed. The tree is dirty and every change below is in the working tree.**

## Where the identity stands

`dynare/diagnostics/sd_gap_irf_decomp.m` runs a census over all 93 shocks (86 with nonzero stderr),
with (B)/(C)/(D) reconstruction asserts firing for every one. Over the 76 shocks that move output:

| worst-horizon error | at the start of the last session | now |
|---|---|---|
| **>50%** | 21 | **3** |
| 20–50% | 20 | 8 |
| 10–20% | 11 | 13 |
| 5–10% | 6 | 13 |
| 2–5% | 16 | 16 |
| 1–2% | 0 | 16 |
| **<1% (CLOSED)** | 2 | **7** |
| mean | 40.9% | **10.9%** |
| median | 22.9% | **4.9%** |

Everything still above 15%:

| shock | now | what is known |
|---|---|---|
| `eps_y_ag` / `eps_ag` | 89.9 / 89.2% | measured: >75% of farm output serves DOMESTIC demand; exports can only carry 23.8% |
| **`eps_ib_m`** | **58.0%** | **never investigated — the largest un-diagnosed item in the model** |
| `eps_ig` | 45.7% | `gi`'s implied import content is **exactly 0** against a requirement of 0.3227 |
| `eps_wnmk` / `eps_pg` | 37.1 / 35.1% | non-market price/wage; G1 ≈ 112% vs G2net ≈ 90%, near-cancelling |
| `eps_ih` / `eps_pih` | 35.0 / 31.1% | `ih` implied content 0.1480 vs requirement 0.3227 |
| `eps_pdw` | 26.6% | ⚠ the one shock materially WORSE across the last session (was 18.3%) |
| `eps_w` | 21.6% | — |
| `eps_ph` | 20.8% | — |
| `eps_pcom` / `eps_cn` | 18.3 / 17.8% | — |
| `eps_q_us` | 15.6% | — |

## THE STRUCTURAL FACT THAT SHOULD DRIVE YOUR PRIORITIES

Derived and verified last session. Do not re-derive it; do use it.

`iad` (the import demand index) is **self-normalising**: its weights are `mu_j*w_j/N` and sum to 1
by construction. Therefore, for *any* `mu_j` whatsoever,

    Σ_j w_j · content_j  ==  w_m  EXACTLY        (content_j = implied import content per $ of j)

while `Σ_j w_j·(1 − routed_j) = 0.4621`. So imports can absorb **0.23 of the 0.4621**, and the
residual **0.2321 is the unrouted mining + dwellings + agriculture GVA weight** — only those sectors
actually responding can close it.

> **Re-weighting `iad` REALLOCATES the identity error between components. It cannot remove it.**

The per-component picture, measured (implied content vs what the identity requires):

| leg | implied | requirement | error |
|---|---|---|---|
| c (non-rent) | 0.2339 | 0.2357 | −0.0017 ✅ |
| ib | 0.2568 | 0.3227 | −0.0659 |
| **ih** | **0.1480** | **0.3227** | **−0.1746** |
| gc | 0.1022 | 0.1228 | −0.0206 |
| **gi** | **0.0000** | **0.3227** | **−0.3227** |

`gi` and `ih` are the two big leg errors and they map directly onto `eps_ig` and `eps_ih`/`eps_pih`.

## TASK 1 — `eps_ib_m` at 58%, completely un-diagnosed

The largest item nobody has looked at. Start by *diagnosing*, not fixing: run the census, read the
`eps_ib_m` detail block (add it to `DETAIL_SHOCKS` in `sd_gap_irf_decomp.m`), and find which
absorber fails. Its census row shows `G1% 59.6 / G2net% 27.7 / MAg% 28.0`, so mining VA is
implicated — `eps_ib_m` is the mining-capex shock and `w_ib_m`/`phi_mcapex_dom`/`omega_m_imp` all
sit on that leg, as does the `s_iad_ne_ibm` recombination. Report what the mechanism is before
proposing a change.

## TASK 2 — `phi_iad_ig`: RE-MEASURE, do not inherit the old verdict

`gi` has an import content of exactly zero against a requirement of 0.3227 — the largest single leg
error left. The leg is **already built and sitting at `phi_iad_ig = 0`** with a disable switch.

SPEC §4g deferred it because it "made the identity worse". **That measurement is stale and its own
stated reason has since been removed.** §4g's argument was that the identity closes against the
model's VA basis "with mining/dwellings/agriculture still unrouted", and that adding the leg diluted
an inflated consumption weight that was standing in for it. Since then: mining responds (Stage G),
dwellings responds (Stage H), agriculture partly responds (Stage I), and the export leg's inflated
base was corrected (`chi_iad_x`). The condition §4g attached to landing it — "it should land WITH
the content closure that removes the leak the inflated weights are standing in for" — is now largely
met. **Re-measure it on the census; do not carry the old verdict forward.**

⚠ **TRAP, and it cost a wasted sweep row last session.** `N_iad_ne`, `N_iad_e`, `w_iad_ne_*`,
`w_iad_e_*` and `s_iad_ne_ibm` are **DERIVED parameters computed in the `.mod` parameter block**.
`set_param_value('phi_iad_ig', 1)` does **not** re-derive them, so a parametric sweep on
`phi_iad_ig` alone measures a model where the leg is on in the equation and every weight still has
its old value — i.e. nothing. `sweep_identity_levers.m`'s `phi_iad_ig` row is **invalid** for this
reason; the fix is in `sweep_iad_export_level.m`'s `setiad()`, which re-derives the whole vector
from the `mu`'s and **asserts** it reproduces the compiled values to 1e-12. Reuse `setiad()`.

## TASK 3 — `eps_ih` / `eps_pih`, and the `mu_iad_ih` wall

`ih` implied content 0.1480 vs requirement 0.3227 — the second-largest leg error. The obvious lever
is `mu_iad_ih`, and it is the one leg the `w_iad` audit says is **genuinely unobtainable in-repo**:
the ABS workbook splits GFCF by *institutional sector* (private / public corporations / general
government), **not by asset type**, so dwellings cannot be separated from other private GFCF. That
reason is real — do not paper over it.

Two honest routes, in order of preference:

1. **Check whether the data objection still holds.** `data/build_io_bridge.m` was extended twice
   last session and turned out to need no new data both times (the three-way export partition was
   already latent in `agri_pos`). Before accepting the wall, look at whether an `ih` import content
   is derivable the same way. If it is, this becomes a tracked, regenerable coefficient and the
   audit's reason 3 falls too.
2. If it genuinely is not derivable, apply the **`chi_iad_x` precedent**: calibrate the leg to close
   the model's own identity, keep wp1044's literal visible and multiply it by an explicit AU factor,
   and disclose it as a calibration that claims nothing about AU import content. That is what
   `chi_iad_x` does and why it sidesteps the audit's three objections — read the long note at its
   assignment in `au_pac.mod` before copying the pattern.

## TASK 4 — `eps_pdw` regressed 18.3% → 26.6%

The only shock materially worse across the last session. Diagnose it. It is the dwellings-price
shock and Stage H put `yhat_dw_gap` into `dln_c`/`ln_C`, so it is the most likely cause — but that
is a hypothesis, not a finding. If Stage H is the cause, the question is whether the rent leg should
respond to a dwellings *price* shock at all (it should not: rent VOLUME is the object, and a price
shock moving `yhat_dw_gap` may itself be the defect upstream).

## TASK 5 — agriculture's domestic absorption (the honest remainder)

`eps_ag` / `eps_y_ag` are stuck at ~89% and the reason is measured, not guessed: full closure
through exports needs farm exports to rise **4.19× faster than farm output**, which is not credible,
because agriculture is 2.13% of GVA but only 0.99% of GDP in direct farm exports. **>75% of farm
output serves domestic demand through the food chain, and the model has no channel for it** (market
VA is demand-determined; farm VA is an exogenous weather AR).

Do not close this with an elasticity. The candidate mechanisms, none yet tested:
- farm output displacing food **imports** (the model now has an import-substitution channel from
  Stage F — see `phi_msub`);
- a food-consumption channel;
- accepting it as an irreducible residual and saying so.

⚠ Related and **recorded but not actioned**: `ln_x_eq`'s rural slice `w_x_ag = 0.10` against an I-O
gross export share `s_xag_val = 0.039502` — **2.5× too high**. Different objects (one is the export
target, one is the content weight), so it was deliberately left alone, but an export target loading
farm output at 2.5× its actual export share deserves its own look.

## Tools you already have — read this before writing measurement code

All in `research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/`. The key trick: **every candidate carries a
disable switch that reproduces the prior model bit-identically**, which turns a structural
perturbation into a parametric one, so a whole design space can be measured off **one compile**.

| file | what it does |
|---|---|
| `sweep_identity_levers.m` | census summary for a list of parameter configurations, one compile. ⚠ its `phi_iad_ig` row is INVALID — see Task 2 |
| `sweep_iad_export_level.m` | 2-D grid over an iad leg's level and composition; contains **`setiad()`**, which correctly re-derives the whole iad weight vector and self-checks to 1e-12 |
| `derive_iad_export_calibration.m` | derives a leg calibration from the identity, solves the self-normalisation **fixed point**, and reports the effect on **every other leg** |
| `probe_combined_displacement.m` | jumper-root displacement for a set of configurations, one compile |
| `sweep_reader_rootdisp.m` | the §1.-4 per-reader-class cost table |

REGIME=0 is purely backward, so `resol()` **cannot** re-solve after `set_param_value` (it dies in
`stochastic_solvers` on `dr.eigval`). Build the transition from the dynamic Jacobian instead,
`T = -J0\Jm1`, exactly as `gates/check_bk_var.m:33-43` does — `dynamic_g1` reads `M_.params`, so it
picks up swept values with no recompile. Both sweep scripts do this and assert purely-backward.

## Live switches (all verified bit-identical at their disable value)

| switch | live value | disable | what it is |
|---|---|---|---|
| `phi_cap_rec` | 1 | 0 | Stage A, EC mirror in `ln_Q_E` |
| `phi_sup_rec` | 1 | 0 | Stage E, IS-residual counterpart |
| `m_xres`/`n_xres` | live | `= m_x`/`n_x` | export content split |
| `phi_msub` | 1 | 0 | Stage F, import substitution |
| `chi_xsup` | 1 | 0 | Stage G, mining supply push |
| `eta_xm` | 1.2235 | 1.0 | resource-export elasticity (identity value) |
| `chi_iad_x` | 0.744662 | 1 | export iad level calibration |
| `q_iad_xnr` | 1.705474 | 1 | export iad res/non-res composition |
| `chi_csup` | 1 | 0 | Stage H, rent consumption = dwellings VA |
| `chi_xag` | 1 | 0 | Stage I, three-way export content + ag push |
| `phi_iad_ig` | **0** | — | built, **deferred, and owed a re-measure** (Task 2) |

## Standing constraints

- **Never commit, push, branch or stash unless asked.** Leave the tree dirty and report.
- Never run two Dynare-compiling scripts concurrently — they share `dynare/au_pac/`.
- **Build every change with a disable switch that reproduces the prior model bit-identically, and
  verify it.** Where a report-diff cannot isolate the change (because something else moved too),
  verify the switch **by algebra** instead — e.g. Stage I was verified by showing
  `m_xoth − m_xnr == 0.000e+00` exactly and that the added terms multiply an identically-zero
  driver. That is a better proof than a diff, not a weaker one.
- **The (D) reconstruction assert is your friend — it has caught two latent defects.** Both times a
  decomposition script read a *different* driver from the one the `.mod` accumulator reads
  (`dln_x_res` vs `dln_x_res_cap`; `dln_k_dw` vs `dln_k_dw_use`), and both were invisible until the
  relevant coefficient stopped being zero. **After any change to an accumulator's driver, check that
  BOTH `sd_gap_decomp.m` and `sd_gap_irf_decomp.m` read the same object.**
- `drift_ok` in `gates/check_bk.m` is a **two-sided tripwire against a pinned measured root**, not a
  veto. It fires on any adjudicated change; the re-pin procedure is written at the `EIG_PIN`
  definition. Current pin `EIG_PIN.R2 = 1.089948`, `R1 = 2.216626`. **Never widen
  `EIG_DRIFT_TOL`.** Determinacy is `bk_ok` (`n_exp == nsfwrd`), which holds out to `max|eig|`
  ≈ 1.1183 — ~75× beyond where the old band sat.
- **Check H `(h)`** is a text hash over the two demand-accumulator RHS; it fires on any rewrite even
  when numerically inert. Re-pin deliberately with `--print-eq-hashes`, and confirm **(a)/(b)** still
  pass — those are the substantive tests.
- **Content parameters: type the `*res`/`*ag` legs, derive the `*nr`/`*oth` legs as residuals.**
  Typed values miss Check H (a)'s 1e-9 tolerance by ~1e-05.
- Any `.mod` comment asserting "X feeds nothing live" / "reporting-only" is a falsifiable claim
  checked by Check E. Several have been corrected; several more went stale mid-session and were
  corrected in place rather than left standing.
- ⚠ **"A gate report is not proof the gate ran."** This bit again last session: the census report was
  left on disk from an isolation run at `chi_xag = 0` and nearly reported as the final state
  (`eps_ag` 113.0% instead of 89.2%). It was caught only because `sd_gap_irf_decomp` stamps
  `shasum -a 1 au_pac.mod` in its header — **check that stamp against the live file**. The gate
  reports that carry no hash would not have been catchable.
- `sd_gap_decomp.m`'s M1 control pin needs re-pinning after any change that moves it. Current pin
  **0.2930**. This is bookkeeping so the assert keeps working — it is **not** a target, and the
  scope note at the top of this prompt applies.

## Gate battery (register §3), all currently PASS

`check_bk_var` · `check_bk` REGIME=2 · `check_bk` REGIME=1 · `check_identities` · `check_nl` ·
`check_weight_closure.py` 10/10 · `check_structural_claims.py` · `find_dead_names.py` 0/0/0 ·
`check_gn_residuals` (1.11e-16) · C21 fragility (5 PASS / 3 FAIL both arms, verdicts unchanged;
R0 overshoot 73% consumed) · `irf_uncertainty_bands` (pin at p60.5, inside the band) · `repin_irf` +
`derive_nominal_pins` 4/4 + `derive_supply_pins` · `sd_gap_decomp` · `sd_gap_irf_decomp`.

Dims **417 endo / 93 exo / 683 param**. Run `check_gn_residuals` from the repo root with
`addpath('dynare'); addpath('dynare/gates')` — the bare `-sd dynare` form fails on a path bug.

**Not run, owed before any commit:** `bash dynare/aux/check_tier3_sync.sh` — it needs a clean tree
and git-mutates, so it can only run post-commit.

## Known defects not yet fixed

- `model_facts.py` stamps the **git blob** hash while the diagnostics stamp `shasum -a 1` — two
  conventions for the same file, so comparing stamps falsely reads as staleness.
- `research/` is gitignored wholesale (`.gitignore:212`), **including `research/open project
  issues.md` — the register itself**. Worth confirming with the principal whether that is deliberate.
- `sd_gap_decomp.m`'s `phi_cap_rec = 0` arm (`CONTROL_PIN_PHI0 = 1.8641`) is pinned against a model
  that now also carries six further switches, none of which is wired to `phi_cap_rec`. That arm has
  drifted further with every change and a failure of it is **expected**, not evidence of a defect.
  The honest fix is to select the pin on the whole switch vector.
- `repin_irf` prints `*** ORDERING CHANGED ***`: the `yhat_au` trough ordering is now
  MCE −0.4628 | VAR −0.4535 | HYBRID −0.4448, i.e. full-MCE is deepest where HYBRID used to be.
  Recorded, never adjudicated.
- C21's `HUMP_THRESH = 0.25%` has still not been revisited; the R0 baseline sits at +0.1827%.
