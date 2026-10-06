# Handoff prompt — GDP(E)=GDP(P) identity: interrogate the table

Paste everything below the line into a fresh session.

---

## The task

I'm working on AUSPAC (read `CLAUDE.md` first). The requirement, unchanged: **an identity in
simulation — ΔGDP-E ≡ ΔGDP-P, shock by shock, horizon by horizon.**

**Your job this session is to work through the identity table below and investigate every
remaining issue in it.** Not to build the next stage — to understand what the table is telling us.
Several sessions have now added mechanisms (Stages A–N) and the census has stopped improving; I
want to know what is actually left before anyone builds anything else.

The table is at `research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/identity_table.txt`, regenerable by
`probe_identity_table.m`. Regenerate it first and confirm it matches — a gate report is not proof
the gate ran, and the header stamps `shasum -a 1 au_pac.mod`.

**⚠ SCOPE, STATED ONCE AND BINDING: I care about the ACCOUNTING ONLY.**
- Do **not** benchmark against ABS data. That is not the test and never was.
- **I do not care about the standard deviation of anything.** Not `std(yhat_au)`, not `std(sd_gap)`,
  not variance shares, not shock `stderr`s. Do not report it, do not optimise for it, do not raise
  it. `std(sd_gap)` exists in the repo only because `sd_gap_decomp.m`'s M1 assert pins it. Re-pin
  and say "re-pinned", nothing more.

Prior work: `research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/`, gitignored, on disk only. **`SPEC.md` is
the implementation record** — §4x/§4y/§4z/§5a–§5d are the last session. Everything is committed,
tree clean, last commit `47d18d34`, model `sha1=0e53efd5…`, dims **419 endo / 93 exo / 693 param**.

## The table

Col 2 = `max_h |sd_gap| / max_h |yhat_au|` (scale-free, `stderr` cancels).
Col 3 = `max_h |sd_gap| × 100`, pp of GDP. Sorted by absolute pp.
`sd_gap = yhat_E − yhat_au` = demand-side GDP gap minus GVA-side GDP gap.

| shock | % dev | pp | | shock | % dev | pp |
|---|---|---|---|---|---|---|
| eps_c | 9.2% | 0.0568 | | eps_pibar_au | 19.1% | 0.0037 |
| eps_ib_nm | 18.3% | 0.0336 | | eps_wdr | 12.5% | 0.0035 |
| eps_pcom | 12.3% | 0.0333 | | eps_LB_firms | 19.8% | 0.0035 |
| eps_s | 7.7% | 0.0286 | | eps_pc | 6.3% | 0.0034 |
| eps_x | 17.9% | 0.0278 | | eps_prop | 8.2% | 0.0034 |
| eps_pib | 18.0% | 0.0273 | | eps_g | 2.6% | 0.0031 |
| **eps_pQ_nm** | **32.8%** | 0.0268 | | eps_ig | 7.4% | 0.0030 |
| **eps_w** | **43.4%** | 0.0261 | | eps_to | 8.8% | 0.0025 |
| eps_wtH | 8.5% | 0.0216 | | eps_ibar | 10.0% | 0.0022 |
| eps_ib_m | 17.0% | 0.0213 | | eps_hstar | 2.8% | 0.0022 |
| eps_i | 9.8% | 0.0189 | | eps_BBB | 19.4% | 0.0021 |
| eps_cn | 12.3% | 0.0167 | | eps_m_e | 4.8% | 0.0020 |
| eps_ag | 11.8% | 0.0148 | | eps_ih | 3.4% | 0.0019 |
| eps_q_m | 6.2% | 0.0140 | | eps_nmk | 1.4% | 0.0018 |
| eps_pi_us | 6.6% | 0.0127 | | eps_tr | 8.3% | 0.0017 |
| eps_m_ne | 5.3% | 0.0116 | | eps_10y | 6.3% | 0.0017 |
| eps_ustp | 9.4% | 0.0097 | | eps_DSR | 9.2% | 0.0015 |
| eps_tau_PAYG | 8.9% | 0.0095 | | eps_nt | 1.9% | 0.0014 |
| eps_gprod | 10.5% | 0.0090 | | eps_ustar | 3.0% | 0.0013 |
| eps_q_us | 14.8% | 0.0088 | | **eps_wnmk** | **83.0%** | 0.0012 |
| eps_COE | 21.4% | 0.0084 | | eps_n_nm | 11.3% | 0.0012 |
| eps_e_perm | 8.9% | 0.0079 | | eps_lh | 9.2% | 0.0012 |
| eps_d2y | 8.9% | 0.0074 | | eps_q_dw | 4.0% | 0.0010 |
| eps_pcm_f | 8.5% | 0.0074 | | eps_lfpstar | 3.0% | 0.0010 |
| eps_lev | 21.2% | 0.0068 | | eps_pop_bar | 2.7% | 0.0008 |
| eps_pm_ne | 6.5% | 0.0057 | | eps_uc_tr | 8.7% | 0.0008 |
| eps_tp | 8.1% | 0.0056 | | eps_stamp | 8.8% | 0.0008 |
| **eps_pg** | **72.7%** | 0.0054 | | eps_fw | 8.8% | 0.0007 |
| eps_iv | 1.4% | 0.0052 | | eps_pm_e | 9.8% | 0.0007 |
| eps_ph | 6.9% | 0.0050 | | eps_lambdaN_LR | 9.4% | 0.0007 |
| eps_q | 1.8% | 0.0047 | | eps_ibar_us | 5.1% | 0.0006 |
| eps_pfuel | 17.8% | 0.0040 | | eps_pibar_us | 5.6% | 0.0006 |
| eps_pi | 5.3% | 0.0040 | | eps_lfp | 11.9% | 0.0005 |
| **eps_pdw** | **46.1%** | 0.0037 | | eps_dep_inc | 9.2% | 0.0004 |
| **eps_y_ag** | **93.6%** | 0.0037 | | eps_y_nmk | 2.6% | 0.0003 |
| | | | | eps_i_us … eps_tau_GST | 4–22% | <0.0003 |

**MEAN 13.4% / 0.0067 pp · MEDIAN 8.9% / 0.0024 pp · SUM 0.5721 pp.** 86 shocks with nonzero
stderr; 76 move output, 10 do not (`eps_v`, `eps_wm`, `eps_tau_prop`, `eps_px`, `eps_h`,
`eps_BLR`, `eps_MAPI`, `eps_MAPU`, `eps_dy_bar`, `eps_u_meas`) and are trivially closed.

⚠ **Column 3 is 1-std scaled and therefore DEPENDS on `stderr`**, which column 2 cancels. It
answers "is this big in pp?", never "which is worse". A large % on a tiny pp is a first-order
accounting defect on a shock that happens to be calibrated small — `eps_wnmk` at 83.0% / 0.0012 pp
must not be dismissed.

## What I have already noticed in it — leads, not conclusions

**Verify each of these before building on it. Where I say "measured" it is; where I say "looks
like" it is an unverified pattern and your first job is to confirm or kill it.**

### (a) MEASURED: the uncovered content is two blocks, not seventy-six

`w_k·(1−m_k−n_k)` by leg (compiled), and what each is made of (`io_bridge_coefficients.csv`,
per dollar):

| leg | contributes to GDP | dominant component of its uncovered content |
|---|---|---|
| **consumption** | **0.2260** | **dwellings VA 40.6%** (imputed rent, `dw_c` = 0.1766); imports+tax 52.7% |
| **exports** | **0.1431** | **mining VA 69.8%** (`mn_x` = 0.4060, resource exports); imports+tax 22.6% |
| business inv | 0.0459 | imports+tax 89.8% |
| govt consumption | 0.0224 | imports+tax 90.6% |
| dwelling inv | 0.0129 | imports+tax 87.1% |
| govt inv | 0.0118 | imports+tax 90.7% |
| **TOTAL** | **0.4621** | |

**Dwellings-via-consumption (0.0971 of GDP) and mining-via-exports (0.1015) are 43% of ALL
uncovered content.** Everything else is dominated by the import+tax leak, which is what the `iad`
block already exists to reproduce. So there are plausibly only **two** structural holes plus an
import-block calibration question — not a long tail of shock-specific defects.

### (b) LOOKS LIKE: the % column has three clusters and a handful of outliers

Unverified, and worth an hour before anything else:

- **~1–3%**: `eps_iv` 1.4, `eps_nmk` 1.4, `eps_q` 1.8, `eps_nt` 1.9, `eps_g` 2.6, `eps_y_nmk` 2.6,
  `eps_pop_bar` 2.7, `eps_hstar` 2.8, `eps_ustar` 3.0, `eps_lfpstar` 3.0. **Supply/potential
  shocks — and for these WORST% is actively misleading, see (c).**
- **~8–10%**: `eps_c` 9.2, `eps_i` 9.8, `eps_wtH` 8.5, `eps_tau_PAYG` 8.9, `eps_e_perm` 8.9,
  `eps_d2y` 8.9, `eps_ustp` 9.4, `eps_to` 8.8, `eps_stamp` 8.8, `eps_fw` 8.8, `eps_DSR` 9.2,
  `eps_lh` 9.2, `eps_dep` 9.2, `eps_dep_inc` 9.2, `eps_uc_tr` 8.7, `eps_tot_perm` 8.7,
  `eps_lambdaN_LR` 9.4, `eps_tau_GST` 9.4, `eps_pm_e` 9.8, `eps_ibar` 10.0 — **twenty shocks**.
  All plausibly consumption/household-income channel.
- **~17–22%**: `eps_ib_nm` 18.3, `eps_pib` 18.0, `eps_x` 17.9, `eps_pfuel` 17.8, `eps_ib_m` 17.0,
  `eps_COE` 21.4, `eps_lev` 21.2, `eps_LB_firms` 19.8, `eps_BBB` 19.4, `eps_pibar_au` 19.1,
  `eps_tau_CIT` 21.7. All plausibly investment/financial channel.

**A cluster that tight is one number, not eleven or twenty.** If it holds, the whole middle of the
table collapses to two constants and the worklist is much shorter than it looks. ⚠ My first attempt
at a mechanism for it was WRONG — I predicted the investment cluster should sit *below* the
consumption cluster from per-dollar uncovered content (ib 0.3532 vs c 0.4109) and it sits *above*.
So the absorption (`theta_E` filter + Stage A `cap_rec_E`) must differ by shock persistence. **Do
not adopt my story; derive it.**

### (c) MEASURED, and the single most important caveat on the whole table

There are **two** metrics and the census prints both. `sd_gap` is the wedge **after** the `theta_E`
filter and **after** Stage A's `cap_rec_E` production mirror. `D = ln_Q_div − ln_Q` is the raw
accounting failure **before** both. `FREE% = max_h|D| / max_h|ln_Q_div|`.

    shock      yhat_au    ln_Q   ln_Q_div   D=div-Q   sd_gap   WORST%   FREE%
    eps_nmk     0.1311  0.1311     0.0231    0.1542   0.0018     1.4    668.9
    eps_q       0.2687  0.2687     0.0982    0.3160   0.0047     1.8    321.7
    eps_nt      0.0773  0.3067     0.1359    0.1738   0.0014     1.9    127.9

**`ln_Q` moves 5.7× `ln_Q_div` — production moves and expenditure does not follow — and column 2
calls it 1.4%-closed**, under-reporting the raw wedge ~86×. `sd_gap` responds to the *growth* wedge
`dD`, so a wedge that opens once and persists as a *level* contributes nothing ongoing; and
`cap_rec_E` mirrors production straight into `ln_Q_E`. Both are legitimate and adjudicated. The
consequence is that **the bottom-left of the table (the ~1–3% cluster) contains the model's largest
accounting failures, and the table as printed hides them.**

FREE% census-wide: mean **46.94%**, median **29.70%**, against WORST% mean 13.41 / median 8.90.

⚠ **`theta_E` is NOT A LEVER.** Do not touch it. `theta_E = 0.30` flatters the census by shrinking
the wedge by fiat without closing any accounting.

### (d) The outliers, and what is already known about each

| shock | % dev | pp | status |
|---|---|---|---|
| `eps_y_ag` | 93.6% | 0.0037 | Farm **potential**. Stage N gave it a farm-export capacity leg (raw wedge −15.6%) but WORST% rose because `max\|yhat_au\|` fell faster. **43.7% of agriculture VA reaches final demand through CONSUMPTION and there is no farm→consumption channel at all.** See §5d. |
| `eps_wnmk` | 83.0% | 0.0012 | FREE% only **27.9%** — its gross expenditure legs are ~7× its net output effect, so the headline is largely a degenerate denominator. Diagnosed to the Stage F import-substitution routing of the import EC's price legs. |
| `eps_pg` | 72.7% | 0.0054 | Same channel. **PHASE defect**: was closed at its own peak and failed at h=3. |
| `eps_pdw` | 46.1% | 0.0037 | Same cluster. Stage H was REFUTED as the cause. |
| `eps_w` | 43.4% | 0.0261 | **Largest pp of the outliers.** G2-LED (imports move with no domestic counterpart). |
| `eps_pQ_nm` | 32.8% | 0.0268 | G2-LED, same. |

The fix scoped for the `wnmk`/`pg`/`pdw` cluster is **Stage L**: a shadow EC recursion per import
twin (≈6 new state variables) separating the price-driven component of the import response from the
Stage F driver. Scoped in §4w(i); `probe_price_cluster.m` is the harness, 21 configurations off one
compile. ⚠ `phi_msub` is **monotone** on the census (0 → 16.70 … 1.00 → 9.82) — no interior
optimum, do not re-run that grid, do not propose a scaled `phi_msub`.

## Questions I actually want answered

1. **Is (b) real?** If the ~9% and ~19% clusters are each one number, what is that number and what
   sets it? Confirm or kill; do not adopt my refuted story.
2. **What is the floor?** With `0.2321` of GVA unrouted (mining 0.1180 / dwellings 0.0928 /
   agriculture 0.0213), what is the *best achievable* census without routing it? If the ~9% cluster
   IS the floor, then most of this table is already closed and the worklist is (a)'s two blocks
   plus the outliers.
3. **Dwellings-via-consumption (0.0971) and mining-via-exports (0.1015).** These are the two big
   holes. Mining-via-exports should be the easier one — resource exports are already
   supply-determined (`dln_x_res`, Stage G) and `mn_xres` = 0.735 is measured. Why is that VA still
   unrouted, and what would routing it take?
4. **The 10 no-output shocks** are marked trivially closed. Verify that is true rather than a
   division-by-zero artefact — `sd_gap` should be identically 0, not merely small.
5. **`eps_iv` reads 1.4% / 0.0052 pp.** An inventory shock. Given `iv_gap` enters GDP-E and GDP-P
   identically and cancels from `sd_gap` by construction, why is it nonzero at all?

## Tools — read this before writing any measurement code

All in `research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/`. **Every candidate carries a disable switch that
reproduces the prior model bit-identically**, so a whole design space is measurable off ONE compile.

| file | what it does |
|---|---|
| `probe_identity_table.m` | the table above (+ raw `D` as a 4th column) |
| `probe_free_metric.m` | the WORST%-vs-FREE% levels probe; how the two were separated |
| `probe_ag_disposition.m` | where agriculture VA lands in final demand (closes to 4e-09) |
| `probe_closure_attrib.m` | term-by-term attribution of the closure sum |
| `probe_price_cluster.m` | 21 import-block configurations, one compile |
| `probe_leontief_basis.m`, `probe_corrected_bridge.m` | the Phase 1 bridge diagnosis + Table 17 falsifier |
| `derive_phase1_pins.m` | reads the CSV at run time, re-derives `s_m`/`s_n`, asserts closure at 1e-12 |
| `probe_ag_absorption.m` | ⚠ farm GROSS OUTPUT disposition — **wrong object** for the identity |
| `sweep_identity_levers.m` | ⚠ its `phi_iad_ig` row is INVALID (derived-parameter trap) |

REGIME=0 is purely backward, so `resol()` **cannot** re-solve after `set_param_value` (dies in
`stochastic_solvers` on `dr.eigval`). Build the transition from the dynamic Jacobian,
`T = -J0\Jm1`, exactly as `gates/check_bk_var.m:33-43` does.

⚠ **DERIVED-PARAMETER TRAP.** `N_iad_*`, `w_iad_*`, `s_iad_*`, `om_iad_*`, `phi_mcapex_dom`,
`phi_mcapex_nmk` are DERIVED in the `.mod` parameter block. `set_param_value` on an upstream `mu`
(or `chi_mcapex`, `phi_iad_ig`) does **not** re-derive them — the sweep then measures a model where
nothing moved. Reuse `setiad()`/`setva()` in `sweep_stage_j.m`.

## Live switches (all verified bit-identical at their disable value)

`phi_cap_rec` 1/0 (Stage A `ln_Q_E` mirror — **doing enormous work**, see (c)) · `phi_sup_rec` 1/0
(Stage E) · `phi_msub` 1/0 (Stage F) · `chi_xsup` 1/0 (Stage G) · `chi_csup` 1/0 (Stage H) ·
`chi_xag` 1/0 (Stage I) · `chi_mcapex` 1/0 (Stage J) · `chi_iad_ih` 1.464597/1 (Stage K) ·
`phi_iad_ig` 1/0 · **`chi_ivag` 1/0 (Stage M, farm inventory, EXPENDITURE SIDE ONLY)** ·
**`chi_xagcap` 1/0 (Stage N)** · `eta_xag` 1.0 (identity value 4.19, deliberately NOT imposed) ·
`theta_E` 0.1 ⚠ **NOT A LEVER**.

⚠ **`chi_xagcap` is an open judgment call.** Stage N cuts the raw wedge 15.6% and improves FREE%
(56.6 → 53.0) but worsens WORST% (84.1 → 93.6) because the denominator falls faster. Kept on the
accounting. Set it to 0 to reverse exactly if you decide the headline metric should govern.

## Standing constraints

- **Never commit, push, branch or stash unless I ask.** Leave the tree dirty and report.
- Never run two Dynare-compiling scripts concurrently — they share `dynare/au_pac/`.
- ⚠ **After any change to an accumulator's driver or coefficient, check that BOTH
  `sd_gap_decomp.m` AND `sd_gap_irf_decomp.m` were updated.** The (B)/(C)/(D)/M3 asserts have
  caught this **five** times — most recently Phase 1's `gi` leg (1.6e-07) and Stage M's missing
  15th Level-A leg (5.5e-03).
- ⚠ **THE CLOSURE IS TRANSCRIBED IN THREE PLACES**: `aux/check_weight_closure.py`,
  `gates/check_identities.m` (its own independent copy), and any sweep's `closure()`.
- `drift_ok` in `gates/check_bk.m` is a two-sided tripwire against a pinned measured root, not a
  veto. Determinacy is `bk_ok` (`n_exp == nsfwrd`), holding to `max|eig| ≈ 1.1183`. Pins
  **R2 = 1.090163**, **R1 = 2.216602**. **Never widen `EIG_DRIFT_TOL`.**
- **Check H (h)** is a text hash over the two demand-accumulator RHS. Re-pin deliberately with
  `--print-eq-hashes`; confirm **(a)/(b)** still pass — those are the substantive tests.
- **Type the `*res`/`*ag` content legs, derive the `*nr`/`*oth` legs as residuals.**
- ⚠ `export_model_object.m` refuses to run if `au_pac.mod` is newer than `+au_pac/driver.m`, or if
  the last compile was at a non-default REGIME. Both guards fired last session — recompile at
  REGIME=0 first.
- Two invocation bugs, same class (missing `gates/` on the path since the 2026-07-27 restructure):

      matlab -batch "addpath('dynare'); addpath('dynare/gates'); check_gn_residuals"
      matlab -batch "addpath('dynare'); addpath('dynare/gates'); addpath('dynare/diagnostics'); run('research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_run.m')"

## Gate battery (register §3), ALL PASS at `47d18d34`

`check_bk_var` · `check_bk` REGIME=2 · `check_bk` REGIME=1 · `check_identities` · `check_nl` ·
`check_weight_closure.py` 10/10 · `check_structural_claims.py` · `find_dead_names.py` 0/0/0 ·
`check_gn_residuals` 1.11e-16 · `check_tier3_sync.sh` 11/11 · C21 (5 PASS / 3 FAIL both arms, all
eight verdicts unchanged) · `repin_irf` + `derive_nominal_pins` 4/4 + `derive_supply_pins` ·
`irf_uncertainty_bands` p59.0 inside the band · Check F 0 mismatches · paper builds ·
`sd_gap_decomp` · `sd_gap_irf_decomp`.

## Closed — do not re-litigate

- **The I-O bridge basis.** Table 7 is the industry×industry inverse of Table 5 and reproduces
  `inv(I−A)` from Table 5's own flows to 1.19e-06. The builder uses Table 5 (numerator) + Table 3
  (denominator), closes to 6e-09 product-by-product, and **asserts** it. The ABS data are sound.
- **`s_m` is no longer a fudge** (0.9854 → 1.0040); the residual is the nominal-vs-chain-volume
  basis of the 0.583 target itself. **Stage K is not exposed** to the old bridge defect (+0.7%).
- **The Phase 1 census regression is explained and was not reverted** (§4y): the closure pins
  *total* uncovered content regardless of basis, so correcting the bridge **reallocated** it toward
  consumption, which moves under nearly every shock.
- **`iv_gap` in `ln_Q` is NOT the defect** — under the model's sales/demand reading of the market VA
  aggregate it is the sales→output conversion and belongs there (§5a).
- **The farm price→income→consumption channel cannot fix `eps_ag`** (wedge peaks at h=0). It IS the
  right channel for `eps_y_ag`, which is permanent. Do not re-refute it — the refutation was
  shock-specific.
- Register §5: `theta_cost=0`, `lambda_hyst=0`, `kappa_nfa=0`, `beta_s_tot=0.0003`, `b_fill_n=0`,
  `a_to_stamp=1.50`, the imposed +1 PV restriction, the insulated belief VAR, the hand-rolled m=1
  MCE recursion. `alpha_c_r=0` is load-bearing.
