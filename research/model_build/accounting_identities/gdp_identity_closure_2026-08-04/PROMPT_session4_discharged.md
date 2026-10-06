# Handoff prompt — GDP(E)=GDP(P) identity closure, next session

Paste everything below the line into a fresh session.

---

## Context

I'm working on AUSPAC (read `CLAUDE.md` first). The requirement, unchanged: **an identity in
simulation — ΔGDP-E ≡ ΔGDP-P, shock by shock, horizon by horizon.**

**⚠ SCOPE, STATED ONCE AND BINDING: I care about the ACCOUNTING ONLY.**
- Do **not** benchmark against ABS data. That is not the test and never was.
- **I do not care about the standard deviation of anything.** Not `std(yhat_au)`, not `std(sd_gap)`,
  not `std(dD)`, not variance shares, not shock `stderr`s, not "is this more or less volatile". Do
  not report it, do not optimise for it, do not raise it as a concern, do not mention it in a
  summary. Two previous sessions spent real effort measuring volatility moves and **every one of
  them was irrelevant to the task**. If a change closes the accounting and moves a variance, land it
  and say nothing. `std(sd_gap)` appears anywhere in this repo only because one diagnostic asserts a
  pin on it and the pin has to be maintained so the assert keeps working — that is bookkeeping, not
  a goal, and re-pinning it needs no comment beyond "re-pinned".
- The one metric is **scale-free**: `worst_j = max_h |sd_gap_j(h)| / max_h |yhat_au_j(h)|` per shock,
  in %. A shock with a tiny `stderr` and a 90% accounting error is a first-order defect.

**⚠ AND A CAVEAT ON THAT METRIC, discovered last session — read it before quoting any census number.**
The census responds strongly to `theta_E`, which is the speed at which `ln_Q_E` error-corrects
*toward* `ln_Q`. `theta_E = 0.30` produces the best census of anything measured to date (mean 7.88 vs
10.34 live) and it is **meaningless** — it shrinks the wedge by fiat without closing any accounting,
and in the limit drives the metric to zero on a model whose accounting is unchanged. **`theta_E` is
not a lever. Do not touch it, and do not treat a census improvement as real without asking whether
it came from damping.** Fixing the metric so this cannot happen is Phase 4 below.

Prior work is in `research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/` (note `research/` is gitignored, so it
is on disk only):

- **`SPEC.md`** — the implementation record. §4u–§4w are the last session.
- `ROOT_DISPLACEMENT_RULING.md` — register §1.-4, discharged and adjudicated.
- `PROMPT_session3_discharged.md`, `PREV_SESSION_PROMPT_discharged.md` — the two prior handoffs, all
  tasks done.
- The measurement harnesses under "Tools you already have". **Read that section before writing any
  new measurement code** — the expensive parts are built.

**Nothing is committed. The tree is dirty and every change below is in the working tree.**

## Where the identity stands

`dynare/diagnostics/sd_gap_irf_decomp.m` runs a census over all 93 shocks (86 with nonzero stderr),
with (B)/(C)/(D) reconstruction asserts firing for every one. Over the 76 shocks that move output:

| worst-horizon error | two sessions ago | last session start | now |
|---|---|---|---|
| **>50%** | 21 | 3 | **2** |
| 20–50% | 20 | 8 | **4** |
| 10–20% | 11 | 13 | 14 |
| 5–10% | 6 | 13 | 17 |
| 2–5% | 16 | 16 | 34 |
| 1–2% | 0 | 16 | 3 |
| **<1% (CLOSED)** | 2 | 7 | 2 |
| mean | 40.9% | 10.90% | **10.34%** |
| median | 22.9% | 4.92% | 5.00% |

**Read both halves of that honestly.** The tail is much better — `>20%` went 11 → 6. The near-closed
set is worse, and it is the same cause: the `s_m`/`s_n` closure rescale (Phase 1 below) charges a
data defect to the contents, so giving any component its correct content makes the fudge on the
remaining ones grow.

Everything still above 15%:

| shock | now | what is known |
|---|---|---|
| `eps_y_ag` / `eps_ag` | 91.1 / 88.8% | wedge peaks at **h=0**; only the inventory route can reach it (Phase 2) |
| `eps_wnmk` | 49.1% | LEVEL defect; Stage F routing the RER leg of the import EC (Phase 3) |
| `eps_pg` | 45.7% | **PHASE** defect — CLOSED at its own peak (−0.5%), fails at h=3. Same channel |
| `eps_pdw` | 33.6% | same channel (`phi_msub` +8.5pp, `q_iad_xnr` +11.6pp; Stage H was REFUTED as the cause) |
| `eps_w` | 21.9% | same cluster |
| `eps_pQ_nm` | 18.5% | same cluster |

## PHASE 0 — commit, then run the one gate that has been owed for two sessions

Everything landed is gate-clean and the Phase 1 defect predates all of it, so there is no reason to
hold. **I commit — you never commit, push, branch or stash.** Ask me to commit Stages J/K +
`phi_iad_ig`, then run `bash dynare/aux/check_tier3_sync.sh`. It needs a clean tree and it
git-mutates, so it has been un-runnable for two sessions and is the only battery leg with no recent
evidence.

## PHASE 1 — ⚠⚠ THE LEONTIEF BRIDGE DOES NOT CLOSE. This blocks all content work.

Found last session and it sits underneath every content coefficient in the model. Measured, not
inferred (`probe_closure_basis.m`, and the diagnostic now built into `data/build_io_bridge.m`):

    sum(B * f_totalFD) / GVA(V1)   = 1.020185     [1.000000 required]
    sum(L * f_totalFD) / sum(x)    = 0.988662     [1.000000 required]
    sum|L*f - x| / sum(x)          = 0.092855     [0 required]

`B = V_hat*(Table7/100)` is only meaningful if `(I−A)^{-1}·f` returns the gross-output vector. It
does not. The aggregate miss is 2%; **the product-level miss is 9.29% of gross output**, with rows
off by −57.9% (IOIG 1701), −37.6% (5701), −37.5% (9402), −33.4% (6601), −31.7% (2401), **+28.9%
(IOIG 3001)**, +24.6% (3901), +23.9% (3002).

**What it means:** `s_m = 0.9715` is charging a **bridge defect** to the **contents** — the part
that is measured. And every `m_*`/`n_*` in the model carries a product-level uncertainty larger than
any of the content corrections this programme has been layering on top of them.

⚠ **IOIG 3001 is the row Stage K rests on.** Stage J is not exposed (it is a *relative* statement —
mining capex routed the same as any other capital-goods dollar — so it holds whatever the absolute
level). **Stage K's magnitude is exposed**; its direction is robust (residential construction is
unambiguously less import-intensive than a bundle containing machinery and equipment) but the
+13.1% is not a 3-s.f. number.

**Do it as a bounded diagnostic, not an open-ended rebuild. Three steps, in order:**

1. **Identify what Table 7 actually is.** `data/io_tables_australia.xlsx` has a `table` contents
   sheet (the C4 note used it). The ABS I-O suite ships several total-requirements variants —
   industry×industry vs product×product, direct vs indirect allocation of imports.
   `build_io_bridge.m` assumes one and has never checked.
2. **Build the inverse from the table's own flows and compare.** Take Table 2's 115×115 intermediate
   block `Z`, form `A = Z·diag(1/x)`, `L_own = inv(I−A)`. By construction `L_own·f ≡ x`. Compare
   `L_own` against `Table7/100` cell by cell. **This is decisive either way**: either Table 7 is a
   different object — and the fix is to stop using it, which is self-contained and needs no new data
   — or `L_own` also fails and the problem is in `f` or `x`.
3. **Only then** re-derive every `m_*`/`n_*`, re-run `derive_stage_jk_pins.m` (it asserts the closure
   on its own printed literals at 1e-12), and re-measure the census. Stage K's magnitude gets
   re-derived for free.

**STOP AND RE-SCOPE if `L_own` also fails** — that is a data-acquisition problem, not a modelling
one, and it should not be worked around inside a session.

Phases 2–4 are deliberately chosen to be **bridge-independent**, so the session is not blocked if
Phase 1 turns out to be large.

## PHASE 2 — Stage M: agriculture inventories. The biggest single payoff left.

`eps_ag` / `eps_y_ag` at 88.8% / 91.1% are the only two shocks above 50%.

**My own previously-proposed fix is REFUTED and should not be re-attempted.** The farm-supply →
food-price channel (`pi_au_food` carries no farm-output term — true, and a real structural absence)
**cannot close this**: `eps_ag`'s wedge peaks at **h = 0** (−0.1084 pp against `yhat_au` +0.1216 pp).
Farm VA hits GDP-P at impact; a price → real-income → consumption channel operates over quarters.

**The mechanism that can is inventories, and it is an accounting statement rather than an
elasticity** — the same character as Stage H, which is why it is allowed where an elasticity is not.
An unsold harvest **is** inventory accumulation in the same period: a GDP-E component matched by farm
VA on the GDP-P side. Measured destinations of farm output (`ag_absorption_probe.txt`): 64.3%
intermediate use by food manufacturing, 12.6% direct household consumption, 19.7% direct exports.

**⚠ ASK ME FOR A RULING BEFORE EDITING ANYTHING.** The obstacle is a convention, not a wire:
`iv_gap` currently enters **both** `ln_Q_div` (GDP-E) and `ln_Q` (GDP-P) identically, so it cancels
out of `sd_gap` and can absorb nothing. Production-side GDP is GVA plus taxes — inventories are an
expenditure component — so `ln_Q = Σ VA + iv_gap` may itself be the defect. That is my call to make.
Bring me the algebra and the options; do not pick one.

## PHASE 3 — Stage L: separate the price-driven import response

Diagnosed to the channel last session, and **a calibration fix is ruled out by measurement**.

Only the `iad` term of the import response has a VA-side mirror by construction:

    ln_m_ne_eq = beta_m_ne*ln_d_iad_ne + gamma_m_ne*RER + gamma_m_pne*(relative import price)
    dln_m_ne   = b0_m_ne*m_ne_gap(-1) + b1_m_ne*dln_m_ne(-1) + iad + eps_m_ne

The EC carries the **price** legs, and Stage F (`phi_msub`) routes them as one-for-one displacement
of domestic market VA. Measured ceilings (`price_cluster_probe.txt` / `price_cluster_probe2.txt`):
`phi_msub = 0` gives `eps_wnmk` 48.1 → **13.0**, `eps_pg` 44.6 → **16.2** — but costs `eps_pcom`
4.3 → 31.4 and −6.9 on the mean. `gamma_m_ne = 0` localises it to the **RER leg** (wnmk → 27.4,
pg → 27.1) at essentially zero aggregate cost.

⚠ **`phi_msub` is MONOTONE on the census** — 0 → 16.70, 0.25 → 14.43, 0.50 → 12.47, 0.60 → 11.72,
0.70 → 11.00, 0.75 → 10.69, 0.85 → 10.17, 1.00 → 9.82. **No interior optimum.** One-for-one is right
in aggregate; the price cluster's problem is **composition, not level**. Do not re-run that grid and
do not propose a scaled `phi_msub`.

The build is a **shadow EC recursion per twin** (the price-driven component of `dln_m_ne` needs its
own EC *and* its own shadow level, because `ln_m_ne_level` feeds back — ≈6 new state variables),
gated by a `chi_msub_p` switch whose 0 value must reproduce the prior model bit-identically. Both
`sd_gap_decomp.m` and `sd_gap_irf_decomp.m` read the Stage F driver in `G2b` and **both must be
updated together** — see the standing constraint below.

## PHASE 4 — metric hygiene

Add a **`theta_E`-invariant** companion to the census, for the reason in the scope note. Candidate:
normalise by the gross expenditure movement (`max_h |ln_Q_div|`) alongside net output. That also
fixes a degenerate denominator the current metric has on cancellation shocks — `eps_wnmk`'s
individual expenditure legs are ~7× its net output effect (`w_ib*ln_ib` −0.0102 pp against a peak
`yhat_au` of −0.0014 pp), so its 48% is ~7% measured against the gross movement, and the two numbers
answer different questions.

Also worth printing: the census table currently shows `G1% / G2net% / MAg% / Dw%` and **omits the
`G4+G5+G6` bucket, which is computed but never printed**. That is how `eps_ib_m`'s mining-capex row
— 45% of its impact wedge — stayed invisible for three sessions.

## Tools you already have — read this before writing measurement code

All in `research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/`. The key trick: **every candidate carries a
disable switch that reproduces the prior model bit-identically**, which turns a structural
perturbation into a parametric one, so a whole design space can be measured off **one compile**.

| file | what it does |
|---|---|
| `sweep_stage_j.m` | census over a set of configurations, one compile; contains `setiad()` (re-derives the whole iad weight vector, self-checks to 1e-12) and `setva()` (re-derives the `s_m`/`s_n` closure scalars **without needing the raw io_bridge pins** — both closure sums are linear in the contents, so the rescale is a ratio of sums; asserts closure at 1e-12) |
| `derive_stage_jk_pins.m` | prints `.mod` literals and **asserts the closure on the printed values**; carries a falsifier that every published raw io_bridge pin reproduces its compiled literal through the OLD scalar before anything is rescaled |
| `probe_price_cluster.m` | 21 configurations of the import block and every live switch, one compile — the Phase 3 harness |
| `probe_closure_basis.m` | the Phase 1 attribution (weights-vs-contents, and the Leontief closure test) |
| `probe_ag_absorption.m` | the Phase 2 ceilings, from the I-O table; no Dynare |
| `sweep_iad_export_level.m` | 2-D grid over an iad leg's level and composition |
| `derive_iad_export_calibration.m` | derives a leg calibration from the identity, solves the self-normalisation **fixed point**, reports the effect on every other leg |
| `probe_combined_displacement.m`, `sweep_reader_rootdisp.m` | jumper-root displacement harnesses (§1.-4) |
| `sweep_identity_levers.m` | ⚠ its `phi_iad_ig` row is **INVALID** (see the derived-parameter trap below) |

REGIME=0 is purely backward, so `resol()` **cannot** re-solve after `set_param_value` (it dies in
`stochastic_solvers` on `dr.eigval`). Build the transition from the dynamic Jacobian instead,
`T = -J0\Jm1`, exactly as `gates/check_bk_var.m:33-43` does — `dynamic_g1` reads `M_.params`, so it
picks up swept values with no recompile. Every sweep does this and asserts purely-backward.

⚠ **THE DERIVED-PARAMETER TRAP.** `N_iad_ne`, `N_iad_e`, `w_iad_ne_*`, `w_iad_e_*`, `s_iad_ne_ibm`,
`s_iad_e_ibm`, `om_iad_ibm`, `om_iad_e_ibm`, `phi_mcapex_dom`, `phi_mcapex_nmk` are **DERIVED
parameters computed in the `.mod` parameter block**. `set_param_value` on an upstream `mu` (or on
`chi_mcapex`, or `phi_iad_ig`) does **not** re-derive them, so a parametric sweep on the upstream
value alone measures a model where nothing moved. Reuse `setiad()` / `setva()`. This does **not**
apply to editing the `.mod` and recompiling, which re-derives correctly.

## Live switches (all verified bit-identical at their disable value)

| switch | live value | disable | what it is |
|---|---|---|---|
| `phi_cap_rec` | 1 | 0 | Stage A, EC mirror in `ln_Q_E` — **doing enormous work** (mean 10.34 → 26.31 at 0) |
| `phi_sup_rec` | 1 | 0 | Stage E, IS-residual counterpart |
| `phi_msub` | 1 | 0 | Stage F, import substitution — Phase 3 |
| `chi_xsup` | 1 | 0 | Stage G, mining supply push |
| `eta_xm` | 1.2235 | 1.0 | resource-export elasticity (identity value) |
| `chi_iad_x` | 0.744662 | 1 | export iad level calibration |
| `q_iad_xnr` | 1.705474 | 1 | export iad res/non-res composition |
| `chi_csup` | 1 | 0 | Stage H, rent consumption = dwellings VA |
| `chi_xag` | 1 | 0 | Stage I, three-way export content + ag push |
| **`chi_mcapex`** | **1** | 0 | **Stage J**, mining capex routed as an average capital-goods dollar, both sides |
| **`chi_iad_ih`** | **1.687709** | 1 | **Stage K**, dwelling-investment import content (fixed point on `1-m_ih-n_ih`) |
| **`phi_iad_ig`** | **1** | 0 | govt-investment import leg — **turned on**, re-adjudicated |
| `theta_E` | 0.1 | — | ⚠ **NOT A LEVER.** See the scope note. |

## Standing constraints

- **Never commit, push, branch or stash unless asked.** Leave the tree dirty and report.
- Never run two Dynare-compiling scripts concurrently — they share `dynare/au_pac/`.
- **Build every change with a disable switch that reproduces the prior model bit-identically, and
  verify it.** Where a report-diff cannot isolate the change, verify **by algebra** instead — Stage I
  was verified by showing `m_xoth − m_xnr == 0.000e+00` exactly and that the added terms multiply an
  identically-zero driver. That is a better proof than a diff, not a weaker one.
- **The (D) reconstruction assert is your friend — it has caught three latent defects.** Each time a
  decomposition script read a *different* object from the one the `.mod` reads. **After any change
  to an accumulator's driver or coefficient, check that BOTH `sd_gap_decomp.m` and
  `sd_gap_irf_decomp.m` were updated.**
- ⚠ **THE CLOSURE IS TRANSCRIBED IN THREE PLACES AND THEY MUST MOVE TOGETHER**: `check_weight_closure.py`
  checks (a)/(b), `gates/check_identities.m` (its own independent copy — found the hard way last
  session), and any sweep's `closure()`. A change to a demand-accumulator leg breaks all three.
- `drift_ok` in `gates/check_bk.m` is a **two-sided tripwire against a pinned measured root**, not a
  veto. It fires on any adjudicated change; the re-pin procedure is at the `EIG_PIN` definition.
  Current pins `R2 = 1.089919`, `R1 = 2.216602`. **Never widen `EIG_DRIFT_TOL`.** Determinacy is
  `bk_ok` (`n_exp == nsfwrd`), which holds out to `max|eig|` ≈ 1.1183.
  ⚠ The R1 (full-MCE) root was documented as moving ≤1e-6 for every stage; Stages J/K moved it 20×
  that, because the closure scalars move every content at once. That note has been corrected in place.
- **Check H `(h)`** is a text hash over the two demand-accumulator RHS; it fires on any rewrite even
  when numerically inert. Re-pin deliberately with `--print-eq-hashes`, and confirm **(a)/(b)** still
  pass — those are the substantive tests.
- **Content parameters: type the `*res`/`*ag` legs, derive the `*nr`/`*oth` legs as residuals.**
  Typed values miss Check H (a)'s 1e-9 tolerance by ~1e-05.
- Any `.mod` comment asserting "X feeds nothing live" / "reporting-only" is a falsifiable claim
  checked by Check E.
- ⚠ **"A gate report is not proof the gate ran."** `sd_gap_irf_decomp` stamps
  `shasum -a 1 au_pac.mod` in its header — **check that stamp against the live file** before quoting
  any census number. This nearly caused a false report two sessions running. The gate reports that
  carry no hash would not be catchable.
- `sd_gap_decomp.m`'s M1 control pin needs re-pinning after any change that moves it. Current pin
  **0.2440**. Bookkeeping so the assert keeps working — re-pin it and move on, no commentary.

## Gate battery (register §3), all currently PASS

`check_bk_var` · `check_bk` REGIME=2 · `check_bk` REGIME=1 · `check_identities` · `check_nl` ·
`check_weight_closure.py` 10/10 · `check_structural_claims.py` · `find_dead_names.py` 0/0/0 ·
`check_gn_residuals` (1.11e-16) · C21 fragility (5 PASS / 3 FAIL both arms, all eight verdicts
unchanged; R0 overshoot 71% consumed) · `irf_uncertainty_bands` (pin at p60.5, inside the band) ·
`repin_irf` + `derive_nominal_pins` 4/4 + `derive_supply_pins` · `sd_gap_decomp` ·
`sd_gap_irf_decomp` (all (B)/(C)/(D) asserts pass for all 86 shocks).

Dims **417 endo / 93 exo / 689 param**. Census report stamp `2902fdd5…`.
Run `check_gn_residuals` from the repo root with `addpath('dynare'); addpath('dynare/gates')` — the
bare `-sd dynare` form fails on a path bug.

**Not run, owed before any commit:** `bash dynare/aux/check_tier3_sync.sh` — Phase 0.

## Known defects not yet fixed

- **The Leontief bridge** — Phase 1. Now self-asserting: `build_io_bridge.m` prints the three ratios
  every run and writes `leontief_va_ratio` / `leontief_x_ratio` / `leontief_resid_share` into
  `io_bridge_coefficients.csv`. It is deliberately **not** an assert (that would stop the builder,
  and the coefficients are still the best available).
- `sweep_stage_j.m`'s `ihfix()` is evaluated when the config cell is **built**, i.e. before `setva()`
  runs in the same row, so its scale is solved at the pre-rescale `m_ih`/`n_ih`. The landed model
  uses `derive_stage_jk_pins.m`, which is solved in the right order. **The sweep is a search tool,
  the derivation is the pin — never re-derive a pin from the sweep.**
- `model_facts.py` stamps the **git blob** hash while the diagnostics stamp `shasum -a 1` — two
  conventions for the same file, so comparing stamps falsely reads as staleness.
- `research/` is gitignored wholesale (`.gitignore:212`), **including `research/open project
  issues.md` — the register itself**. Worth confirming whether that is deliberate.
- `sd_gap_decomp.m`'s `phi_cap_rec = 0` arm (`CONTROL_PIN_PHI0 = 1.8641`) is pinned against a model
  that now also carries nine further switches, none wired to `phi_cap_rec`. A failure of that arm is
  **expected**, not evidence of a defect. The honest fix is to select the pin on the whole switch
  vector.
- `repin_irf` prints `*** ORDERING CHANGED ***`: the `yhat_au` trough ordering is
  MCE −0.4605 | VAR −0.4508 | HYBRID −0.4423, i.e. full-MCE is deepest where HYBRID used to be.
  Recorded across three sessions, never adjudicated.
- C21's `HUMP_THRESH = 0.25%` has still not been revisited; the R0 baseline sits at +0.1768%.
- `w_x_ag = 0.10` in `ln_x_eq` against an I-O gross export share `s_xag_val = 0.039502` — **2.5×
  too high**. Different objects (export target vs content weight), deliberately left alone, but an
  export target loading farm output at 2.5× its actual export share deserves its own look.
