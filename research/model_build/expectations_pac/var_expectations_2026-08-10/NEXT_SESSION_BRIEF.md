# Investigation brief for a new session — the belief Phillips slope vs the monetary FX sign

> ## ⚠ ANSWERED 2026-08-11 — READ `FX_PHASE_ADJUDICATION.md` IN THIS FOLDER FIRST.
> This brief is kept as the record of the question. **Two of its substantive claims did not survive
> the investigation and must not be carried forward:**
> - **§1 "The ceiling is between 7.0 and 8.0, and the entire data-supported range lies above it."**
>   True as measured, but it is not a ceiling. `fx_ok` tests `max|s_gap|` over 200q and the response
>   is two-phase in *every* regime, so the leg reports which phase is larger. The ratio at the
>   shipped configuration is 0.969; across the whole range 5.1182 → 8.5191 each phase moves under 3%.
>   The Q7 appreciation is ≈ −0.56% at values the gate rejects.
> - **§3 "The hypothesis worth testing first: `b_pi_au_gap` has no inflation attractor … the fix is
>   in the belief inflation row."** Not needed, and it would have reopened a closed ruling for the
>   wrong 7%. The belief `pv_i_uip` leg is 30% of the trough and **7% of the hump**, and switching it
>   off makes the ratio *worse* (1.292). 56% of the hump is the M7 FEER leg, whose REGIME=0-only
>   4.44× `rho_s` level gain the register already has open; at the forward branch's gain the ratio
>   falls to 0.443 and the appreciation deepens.
> - **§4's options 2 and 3 are consequently withdrawn**; §7's owed list is discharged (see the
>   adjudication §5). Register entry: **§1.-34**.


<!-- model-sha1: regenerate with `python3 dynare/aux/model_facts.py --stamp` before quoting values -->
<!-- written: 2026-08-10 | HEAD at writing: 017cf43f | tree: DIRTY (see §2) -->

Paste everything below the line into a new session. It is written to be self-contained.

---

## The task

AUSPAC's belief companion cannot currently hold a data-consistent Phillips slope **and** a
correctly-signed monetary exchange-rate response at the same time. Work out why, and what to do
about it. Do not assume the answer is to pick one — the interesting possibility is that both are
symptoms of something structural in the companion.

Read first, in this order:

1. `research/open project issues.md` §1.-33 (the ruling and its evidence). **The register is
   authoritative for rulings, never for parameter values** — look values up with
   `python3 dynare/aux/model_facts.py <name>`.
2. `research/model_build/expectations_pac/var_expectations_2026-08-10/VAR_EXPECTATIONS_REREAD.md` — the family re-read that
   started this (FR-BDF E-SAT, ECB-BASE, ECB-(RE)BASE, ECB-MC).
3. `research/model_build/expectations_pac/var_expectations_2026-08-10/R2_KAPPA_PI_ADJUDICATION.md` — how the Phillips slope was
   measured, and two wrong turns worth not repeating.

## 1. The conflict, measured

The belief Phillips slope `kappa_pi_belief` (`dynare/au_pac.mod`, model units = percent-native
× 100) is shipped at **5.1182**, which the disclosure block in
`data/pac_blocks/results_esat_bvar.matport.txt` shows is a **1%-contraction prior** — i.e. a
calibration, not a measurement.

**What the data say.** Adjudicated 2026-08-10. The apparent conflict between the ESAT belief row
(+0.1397, t = 2.07) and `estimate_cpi_phillips.m` (−0.015, t = −0.27) was **not** a measurement
conflict: date-aligned onto one key the two sources are the same data (inflation gaps corr
**1.0000**, output gaps **0.9933**), and the only difference is COVID.

| | `kappa_pi` | t | N |
|---|---|---|---|
| with 6 COVID dummies | **+0.1397** | **2.07** | 127 |
| without | −0.0320 | −0.62 | 127 |
| pre-COVID only (to 2019Q4), no dummies | +0.0941 | 1.18 | 107 |
| 2020Q1 onward only, no dummies | −0.1807 | −1.72 | 20 |

Twenty observations flip the sign. The SUR posterior under the repo's prior-width rule (a prior
may not be tighter than its own OLS se) is **0.0852 → 8.5191 model units**, at 31% contraction.

**What the model can carry.** Measured by rebuilding the full chain at each value
(`regen_hpac` → `patch_hpac` → `build_pv_var` → `patch_pv` → `check_bk_var`):

| `kappa_pi_belief` | `s_gap` peak, 100bp tightening | verdict |
|---|---|---|
| 5.1182 (shipped) | −0.5615 @Q7 | appreciation — correct |
| 6.0 | −0.5600 @Q7 | correct |
| 7.0 | −0.5584 @Q7 | correct |
| **8.0** | **+0.5570 @Q20** | **depreciation — wrong** |
| 8.5191 (SUR) | +0.5593 @Q20 | wrong |

**The ceiling is between 7.0 and 8.0, and the entire data-supported range (8.52–13.97) lies above
it.** No overlap. Convention: `s_gap < 0` = appreciation (the UIP equation enforces it —
`s_gap = … − alpha_s_uip·pv_i_uip + …`, `alpha_s_uip > 0`).

**Isolated**: `kappa_pi_belief` alone causes it. With it reverted and the other two adopted
coefficients kept, the gate passes.

## 2. Repo state — read this before running anything

HEAD is `017cf43f` (pushed). **The tree is DIRTY and internally consistent** — the model,
h-vectors and PV literals are all in sync at the *last configuration that passes*, and
`check_bk_var` PASSES on it. Do not `git checkout` anything without reading the diff.

Adopted and sitting in the tree, uncommitted:
- `beta_pc_m_belief` −0.0003 → **0.0193** (ruling 3 — the gate the FX belief state died at)
- `gamma_oil_belief` 0.0239 → **0.0048**
- `lambda_pi_belief` 0.2531 → **0.2578**, `alpha_pc_belief` 0.0010 → **−0.0002** (SUR spillover)
- `kappa_pi_belief` **held at 5.1182** — this is the open item
- `data/pac_blocks/estimate_esat_bvar.m` already carries the widened Phillips-row priors, so
  re-running it reproduces 8.5191
- `data/pac_blocks/estimate_cpi_phillips.m` — date-alignment bug fixed (see §5)
- `data/build_from_manual.m` — now saves a `dates` field; `dynare/estimation_data.mat` has been
  backfilled with it (that file is gitignored and unrecoverable — **do not rebuild it casually**)

**Not yet run for this configuration**: `check_bk` (HYBRID), `DYN_FLAGS="-DREGIME=1" check_bk`,
`repin_irf`, the pin re-derivations, C18, GN, C21, Tier 3, the appendix checks and the paper build.
If you settle the package, the whole battery is owed (`CLAUDE.md` §"standing gate battery").

## 3. The mechanism, as far as it is understood

`pv_i_uip` loads `b_u_gap` at ≈ **−10**, the largest term in the vector. A steeper belief Phillips
deepens the belief disinflation after a tightening; the belief policy rule then eases through both
its legs; the expected policy path turns negative sooner; `s_gap = −alpha_s_uip·pv_i_uip` flips.

**The response is two-phase throughout** — an early appreciation (~Q7) and a later depreciation
hump (~Q20). `kappa_pi` controls which dominates. It is *not* a wholesale sign inversion, and the
`fx_ok` guard tests the **peak**, so it reports which phase dominates. That is a defensible
property to assert but it is coarser than the underlying dynamics; a better diagnostic would
report both phases separately.

**The hypothesis worth testing first:** `b_pi_au_gap` is a pure gap with **no inflation attractor**.
The live model anchors inflation through the semi-endogenous `pibar_au` (`omega_pibar = 0.30`,
reverting at 0.93); the belief companion has no equivalent, so nothing damps the
disinflation → easing → negative-expected-rate feedback. If that is right, the fix is an anchor in
the belief inflation row, not a smaller Phillips slope. **This is a companion-structure change and
would reopen the insulated-belief-VAR closed ruling — do not start it without an explicit decision.**

## 4. The options as they stand

1. **Ship the two that work**, record ruling 2 as *data-supported but blocked by the FX-sign
   constraint*. Honest; leaves the real question open.
2. **Adopt `kappa_pi_belief ≈ 7`** — inside the constraint, below every data estimate. Neither the
   prior nor the measurement; would need disclosing as such.
3. **Attack the root cause** (§3) — the missing inflation attractor, or the `b_u_gap` loading in
   `pv_i_uip`. Most likely to be *right*; most expensive; touches a closed ruling.
4. **Accept the inversion** — argued against: it was fixed earlier the same day, and the three
   expectation regimes would disagree in sign again.

## 5. Traps this session already paid for — do not re-pay them

- ⚠ **`estimation_data.mat` had no date vector**, so consumers aligned it by **length**. It runs
  1993Q2–2026Q1 (132 obs); `l2_data_layer{,_v2}.mat` run 1990Q1–2024Q4 (140 obs). They end **five
  quarters apart**. `estimate_cpi_phillips.m` length-trimmed across that gap, and its
  `assert(numel(piQ)==T_est)` checked the length the trim had just forced to match — **a guard that
  could not fail**. Fixed. **The same missing vector then defeated the diagnostic written to audit
  it**, twice: once appearing to refute the COVID hypothesis, once appearing to show the two output
  gaps were uncorrelated (0.0107) — the scramble signature. Both were the auditor's own bad
  mapping. **Put every series on an explicit date key before concluding anything.**
- ⚠ **Only `estimate_cpi_phillips.m` matched the grep for this pattern, but the grep was narrow.**
  28 estimators read `estimation_data.mat`. Sweeping them is owed.
- ⚠ **`alpha_pc` looks like a 380× miss and is not.** `estimate_cpi_phillips.m` returns 0.3826
  (t = 4.40) with `piQ_gap` entered **contemporaneously**; a companion VAR must lag it, and at
  lagged timing the same coefficient is 0.0425 (t = 0.51). Different objects. Do not transcribe the
  contemporaneous one into the belief row.
- ⚠ **Finishing on a `REGIME=1` gate** leaves `dynare/au_pac/` in the MCE build (424 eqs) and makes
  `check_appendix_tables`/`check_appendix_b` fail spuriously with 12 belief-VAR orphans. Finish on
  REGIME=0.
- ⚠ **Tier-3 Leg D will fire** if the companion moves: `kappa_w = 34.32 / lambda_companion` is a
  *derived* literal. It is currently 416.9313 against `lambda_companion = 0.08231571`. Re-pin per
  the doctrine; never widen the tolerance.
- ⚠ **`.gitignore`'s blanket `*.txt`** swallows new tracked `.txt` under `dynare/aux/`. Check
  `git status` *after* committing and verify in a throwaway clone.

## 6. Standing constraints

- **Never commit, push, branch or stash unless asked.** Leave the tree dirty and report.
- Closed rulings that must not be re-litigated (register §5): `theta_cost=0`, `lambda_hyst=0`,
  `kappa_nfa=0`, `beta_s_tot`, `lambda_rw_lvl`, `b_fill_n=0`, `a_to_stamp`, the imposed +1 PV
  restriction, **the insulated belief VAR**, the hand-rolled m=1 MCE recursion. `alpha_c_r=0` is
  load-bearing. `a1_i = 0.85` (belief rate persistence) is closed under Fix-C — AR(2) kills the
  long end.
- §5.22 ruled the belief states' **magnitudes** diagnostic-only (they run 12–65× their live
  counterparts). That ruling is about magnitudes; it does not bar work on the companion's
  *structure*, but check before assuming.
- Coefficient policy: impose theory targets, estimate speeds and short-run dynamics, calibrate only
  where unidentified — **and disclose when you calibrate**. Never impose a stylised fact against a
  significant estimate.

## 7. Also owed, independent of the above

- **Correct the standing "AU CPI Phillips is flat" claim.** It rests on the uncontrolled estimate
  and is asserted in `CLAUDE.md` (the `theta_yed` note), the RDP, and `EMPIRICAL_ISSUES Issue 3`,
  and is cited elsewhere as corroboration. This is true regardless of what happens to
  `kappa_pi_belief` — the empirical claim is wrong even if the model cannot carry the corrected value.
- Sweep the other 27 `estimation_data.mat` consumers for length-alignment (§5).
- Lift `l2_time_integrity` (in `estimate_esat_bvar.m`) into a shared helper called by the 14
  estimators that read `l2_data_layer`.
- `wt_H_real_gap` is an `OPEN` verdict in `dynare/aux/zero_loaded_verdicts.txt`: the companion
  carries a row whose `b_HtM` is declared and unused in `aux_consumption.mod`, and `b_HtM` was
  retired live on 2026-08-09.
