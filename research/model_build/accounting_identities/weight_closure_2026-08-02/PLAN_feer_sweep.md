<!-- model-sha1: 19426a288ab37db1ec578a10847059ba2b67a78d | repo-head: 522789a5 (model_facts --check echoes head=fd87bb6, a dead pre-history-rewrite SHA -- see MEMO preamble) | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-02 -->

# PLAN — FEER `(theta_nfa, alpha_s_nfa, nfa_reval)` joint sweep (design doc only)

**Workstream C of the weight-closure project. Nothing here is executed or changed in this
workflow** — no parameter value changes, no MATLAB/Dynare run, no file outside this folder
touched. This is the pre-registration instrument required to re-open register §5.36 option
(a); it does not itself re-open it (see §2 gate below).

Evidence markers: [stated] = read from code/register/artefact this session; [computed] = my
arithmetic from [stated] inputs. Values re-verified live this session via
`python3 dynare/aux/model_facts.py <name>` against the FRESH compiled object
(`--check` → FRESH, `mod_sha1=19426a2...`).

---

## 1. Objective

Resolve, as **one pre-registered joint decision**, two open defects of the `s_gap` FEER leg:

1. **The never-swept flag on `alpha_s_nfa = 0.002`** (`au_pac.mod:1447`, model_facts-
   confirmed). The .mod's own `:3161` comment [stated]: "Nobody selected 0.889; it is the
   quotient of two independently-calibrated numbers, and `alpha_s_nfa=0.002` was never swept
   (`research/sessions_archive/session_2026-07-27/B_m7_feer.md`)." The originally cited provenance
   (`diag_sgap_loop.m`) is documented FALSE — that script sweeps only `alpha_s_pi × kappa_w`
   (`B_m7_feer.md:47-52`; register §5.21: "`alpha_s_nfa = 0.002` has NO ratified
   provenance").
2. **The 0.889-vs-0.200 pp/pp branch asymmetry**, an OPEN QUESTION per `au_pac.mod:3161`
   [stated]: in the `PVMODE_iuip==0` branch (REGIME=0) the near-I(1) NFA stock enters under
   `rho_s*s_gap(-1)` (`rho_s=0.775`, `:1371`), giving a long-run level gain
   `alpha_s_nfa/(1-rho_s) = 0.002/0.225 = 0.889` pp of RER per pp of **QUARTERLY** GDP of
   NIIP (≈3.56 pp/pp annual-basis); in the `PVMODE_iuip==1` branch (REGIME=1/2, `:3156`)
   there is no `rho_s` term, so the gain is `alpha_s_nfa = 0.200` pp per pp of QUARTERLY GDP
   (≈0.800 annual-basis). **Unit class is load-bearing:** `nfa_gdp` accumulates
   quarterly-GDP-class flows with no `/4` bridge (`tb_gap :3197`, `inc_out_gap :3203`,
   accumulator `:3205`; register §5.39 states this explicitly), and register §5.36's B8
   finding is precisely a 4× quarterly-vs-annual mismatch in a comparator (moved a t-stat
   from +3.90 to +16.7). Every "pp-of-GDP" figure in this plan is per pp of QUARTERLY GDP
   unless annual is named. (`G_FEER` itself is class-clean — the quarterly/annual factor
   cancels between the flow legs and `1/theta_nfa` — so the 0.8116 figure below stands
   either way.) The `:3161` comment rules the branch asymmetry "an OPEN QUESTION, not a
   design," confining the earlier "by design" ratification to the `beta_s_tot` commodity leg
   only.

**Stakes** (M7 material, provenance scout + register §5.21/§4.3, corroborated by the live
`:3172` comment): the FEER leg delivers **63.31%** of the Q13 commodity-boom RER appreciation
in REGIME=0 and **78.09% / 84.25%** in HYBRID / full-MCE; the reduced-form gain is

```
G_FEER = (w_x_res*w_x - phi_fo*w_qn_m) * (1/theta_nfa) * (alpha_s_nfa/(1-rho_s)) * 100
       = (0.513*0.25 - 0.7*0.118) * (1/0.05) * (0.002/0.225) * 100
       = 0.8116 pp/pp                                                          [computed]
```

(register `:1534`), judged ~7.6× the estimated `theta_rer_com = 0.107` cointegrating
ToT-RER benchmark (`B_m7_feer.md:262-263`; `theta_rer_com` ESTIMATED via
`estimate_rer_commodity.m`, `au_pac.mod:1408`).

**Object-mismatch caveat.** `theta_rer_com` governs the PERMANENT RER trend
(`s_bar = -theta_rer_com*pcom_bar`, `:2513`, routed only into the I(1) level targets
`ln_x_eq`/`ln_m_*_eq`/`e_level`, never into `s_gap`), while `G_FEER` and the Q13 share are a
TRANSITORY commodity-gap response; under a permanent ToT shift the `nfa_bar` re-plumb
(`:3220`) nets the FEER leg's permanent component to zero by construction. Dimensions are
compatible (both pp-RER per pp-pcom), so 7.6× is an **order-of-magnitude bound only** — not
"the model's ToT-RER elasticity is 7.6× the estimate." A matched medium-horizon/transitory
RER-ToT benchmark must be named before adjudicating on it (§6 estimator does this).

## 2. Binding register rulings this plan must honour

- **§5.36 (CLOSED 2026-07-30, no parameter change):** locus settled as `alpha_s_nfa`, not
  `theta_nfa`; the only coherent candidate pair is `(theta_nfa=0.0130, alpha_s_nfa=0.000117)`,
  ruled "a two-parameter structural decision, not a digit change"; interim posture is
  "(c) accept the leg as disclosed-and-unidentified, freeze it," with option "(a) re-open
  `theta_nfa` and `alpha_s_nfa` jointly as one pre-registered decision" recorded as premature
  at that date. **This plan is the pre-registration instrument for option (a)**, but the
  register's stated precondition governs verbatim: **"(a) is premature until B8's unit class
  is adjudicated by a tracked estimator (not a scratch comparator)."** This precondition is
  a BINDING, register-mandated gate on **executing this sweep** — not merely a prerequisite
  of the `nfa_reval` ticket (§5.39) — in addition to the principal explicitly re-opening the
  joint decision. **Until both conditions hold, posture (c) stands and no value moves.**
- **§5.39 (OPEN):** `nfa_reval = 0.45` (`au_pac.mod:1418`, "FLAGGED" unit-class question) is
  a THIRD object of the same joint decision; "Do not re-litigate: `alpha_s_nfa` and
  `theta_nfa` are not to be changed this pass or considered individually." A dedicated
  tracked estimator for the FX-revaluation channel is the stated prerequisite for
  adjudicating `nfa_reval`.
- **`rho_s` absence in the `PVMODE_iuip==1` branch stands** (`au_pac.mod:3160`, RE-MEASURED
  2026-07-30): restoring `rho_s*s_gap(-1)` there fails the committed HYBRID eigenvalue band
  (jumper root 1.087599 → 1.089274 vs band 1.088043) and amplifies the monetary `s_gap` peak
  3.3-3.5×. **No sweep cell may add `rho_s` to that branch.**
- **Do-not-touch:** `kappa_nfa = 0` (consumption/NIIP-wealth leg, CLOSED — CLAUDE.md +
  `au_pac.mod:3199-3201`); `beta_s_tot = 0.0003` (CLOSED; per M6, sweeps of the commodity leg
  must sweep the TOTAL, never that leg alone — not this plan's target); the `nfa_bar` FEER
  re-plumb recursion (`:3220`, ratified 2026-07-04) is not re-specified here.
- `theta_nfa=0.05` is "CLOSED-BY-OMISSION, not CLOSED-BY-DECISION... NOT on the
  do-not-re-litigate list" (§5.36) — legitimately inside the joint sweep.

## 3. Design questions the sweep must answer

**Q1.** Does any `(theta_nfa, alpha_s_nfa)` pair bring the medium-horizon commodity→RER
response into line with the ESTIMATED `theta_rer_com` benchmark while keeping `nfa_gdp`
stationary on an acceptable half-life and all gates green?

**Q2.** Branch parity: with `rho_s` off the table in the `==1` branch, the asymmetry has
exactly three admissible resolutions, adjudicated on sweep evidence:

  (i) **accept and disclose** — document 0.889/0.200 as a measured branch property (upgrade
  the `:3161` OPEN QUESTION to a ruled disclosure);
  (ii) **rebase for LR-gain parity** — load the `==0` branch with `alpha_s_nfa` and the `==1`
  branch with `alpha_s_nfa/(1-rho_s)` (or equivalently define one `alpha_s_nfa_lr` and put
  `alpha_s_nfa_lr*(1-rho_s)` in the `==0` branch) — a wiring change needing its own patch
  spec and full battery;
  (iii) **re-specify the channel** (§5.36 option (b)) — the underlying defect is a near-I(1)
  stock loading a stationary gap (same family as the 2026-06-25 `pcom_bar` lesson quoted at
  `au_pac.mod:3154`); e.g. load the FEER term on `Δ(nfa_gdp - nfa_bar)` or an EC-gap object.
  Out of scope to design here; the sweep only measures whether (i)/(ii) suffice.

## 4. Sweep grid and branches

Axes (current values in **bold**):

- `alpha_s_nfa` ∈ {0, 0.000117, 0.00033, 0.0005, 0.001, **0.002**, 0.004}
  (0.000117 = the `B_theta_nfa` comparator point estimate ≈1.1e-4 rounded to the register's
  quoted candidate; 0.00033 = its 95% upper bound; 0.004 = one doubling above current for
  gradient sign; 0 = leg-off attribution anchor, matching the §5.21 counterfactual).
- `theta_nfa` ∈ {0.0130, 0.02, **0.05**}
  (0.0130 = data-preferred per §5.36; implied `nfa_gdp` EC half-lives: 53.0q / 34.3q / 13.5q
  [computed, `ln0.5/ln(1-theta)`] — **but these are PARTIAL roots, see §4.1**).
- The **coherent pair (0.0130, 0.000117)** is the flagged candidate cell (§5.36); (0.05,
  0.002) is the control cell (current).

### 4.1 The system root is set by the loop, not `theta_nfa` alone

`(1-theta_nfa)` is only the PARTIAL root of `nfa_gdp`: `s_gap` reads
`-alpha_s_nfa*(nfa_gdp(-1)-nfa_bar(-1))` (`au_pac.mod:3150`/`:3156`) and `nfa_gdp` reads back
`+nfa_reval*100*(s_gap-s_gap(-1))` (`:3205`) — a direct loop with gain
`-nfa_reval*100*alpha_s_nfa` on Δ`nfa_gdp`, = -0.09 at today's (0.45, 0.002) and doubling to
-0.18 at the grid's `alpha_s_nfa=0.004`. The analytic half-lives above reproduce exactly from
`ln0.5/ln(1-theta)` but are partial-equilibrium only. **Record a per-cell column: `reval loop
gain = nfa_reval*100*alpha_s_nfa`.** Consequence: `nfa_reval` is not merely an adjudication
object of §5.39 — it multiplies the swept gain, a further reason the decision is
three-object, not two.

### 4.2 Branch/regime coverage

Full 7×3 grid in REGIME=0 (`PVMODE_iuip==0` branch, `au_pac.mod:3150`); in REGIME=2
(HYBRID) and REGIME=1 (full-MCE) (`==1` branch, `au_pac.mod:3156`) run the reduced set
{control, leg-off, coherent pair, 95%-UB pair, ±1 grid neighbours of any REGIME=0 winner}.
If resolution (ii) (§3 Q2) is on the table after the first pass, re-run the reduced set with
the parity rebase so the `==1` branch is judged at matched LR gain. **Serialise all runs**
(shared `dynare/au_pac/` build dir — never concurrent with any other gate/pin/diagnostic).

## 5. What decides (moments and gates, per cell)

Recorded per cell:

1. **Analytic `G_FEER`** (register `:1534` formula, §1 above) — bookkeeping column, computed
   from the cell's parameters.
2. **Commodity-boom RER profile** (the M7 symptom): Q13 peak appreciation and the FEER-leg
   share (leg-off differencing, as §5.21 did: control moved -4.2112%@Q13 → -1.4883%@Q7 with
   the leg killed). Benchmark: implied medium-horizon gain vs the ESTIMATED
   `theta_rer_com = 0.107` cointegration (currently ~7.6× over, order-of-magnitude only —
   §1 caveat).
3. **`s_gap` unconditional std** (`check_moments`) vs data — the leg must not de-volatilise
   or destabilise FX. **Caveat:** `check_moments`' MODEL column is non-convergent for
   unit-root-loading series; use the simulated-path std, not the analytic column, for
   anything reading `nfa_gdp`.
4. **`nfa_gdp` reversion half-life** — measured from the cell's IRF, cross-checked against
   the analytic 13.5q/34.3q/53.0q **with the caveat that these are PARTIAL roots** (§4.1);
   reject cells where `nfa_gdp` is visually non-reverting inside H=200 (the BK-invisible-
   cycle lesson: check spectrum + H=200 component paths, not just eigenvalues). **The
   (theta_nfa=0.0130, alpha_s_nfa=0.004) corner is the designated BK-invisible-cycle RISK
   CELL** — slowest partial EC root (53.0q) combined with the maximum reval loop gain
   (-0.18): give it full spectrum + component-path treatment even if its eigenvalues pass.
5. **All three BK gates** — hard reject on any fail; special watch on the HYBRID `beta_uip`
   jumper-root band given the register §1.-4 ROOT-DISPLACEMENT warning (two adjudicated
   displacements already; a third widening is embargoed pending mechanism analysis).
6. **Monetary IRF invariance check** — the FEER leg should be near-inert under `eps_i`;
   material movement in the monetary pins flags a wiring error.
7. **C18 fan** (`irf_uncertainty_bands`) — on the adopted candidate only, not per cell.

Adoption additionally requires the full register §3 battery + repin, and lands only as the
joint three-object decision (with `nfa_reval`'s §5.39 adjudication either resolved or
explicitly carried forward).

## 6. Estimation option (preferred over pure sweeping, per coefficient policy)

A **tracked** cointegrating NIIP-RER estimator (upgrading the §5.39-criticised scratch
comparator to a first-class artefact, precedent `estimate_rer_commodity.m`):

- **Spec:** ln real TWI (level) ~ NIIP/GDP + ln_pcom control (the `theta_rer_com` leg, so the
  NIIP coefficient is not contaminated by the Dutch-disease cointegration) — Engle-Granger
  and DOLS variants; report the implied `alpha_s_nfa`-class loading and its CI, plus the EC
  speed as an independent read on `theta_nfa`.
- **Data (per data policy — ABS for all Australian series, FRED only foreign):** ABS 5302
  (International Investment Position, NIIP) and ABS 5206 (GDP) for `nfa_gdp` — **the
  denominator MUST be QUARTERLY GDP (ABS 5206 quarterly, NOT annualised, NOT 4q-rolling)**,
  matching the model's `nfa_gdp` unit class (quarterly-GDP-class flows with no `/4` bridge:
  `au_pac.mod:3197`/`:3203`/`:3205`; register §5.39). Report the annual-denominator variant
  as a robustness route only — the register already records the resulting
  `alpha_s_nfa`-class target as route-dependent, ~1.1e-4 (quarterly) to 3.8e-5 (annual), a
  2.95× spread, so a silent denominator choice would predetermine the sweep's verdict. The
  TWI/RER series per the `estimate_rer_commodity.m` precedent; FRED foreign price legs only
  if the real-TWI construction needs them.
- **Companion (prerequisite for the `nfa_reval` third object, §5.39):** the dedicated
  FX-revaluation estimator the register recommends (the scratch side-check was t=+1.46,
  R²=0.044 — "explicitly inconclusive, not a null result").
- **Prior evidence the estimator must confront:** the existing comparator point estimate
  ≈1.1e-4 with 95% UB ≈3.3e-4, against which the committed 0.002 is 18×/6× over
  (`B_theta_nfa_vs_alpha_s_nfa.md:21-24, 237-239, 290-291`) — i.e. a significant estimate
  already exists and the never-impose rule is currently implicated (provenance scout
  verdict); §5.36's ruling that recalibration is unsafe while `theta_nfa` is mis-set is
  precisely why the decision is joint.

## 7. Explicit non-goals

- **Do not touch `kappa_nfa = 0`** (CLOSED consumption/wealth NIIP leg; CLAUDE.md
  do-not-re-litigate list; `au_pac.mod:3199-3201` documents it as deliberately off).
- Do not sweep or re-open `beta_s_tot = 0.0003` (CLOSED), `rho_s = 0.775`'s presence/absence
  per branch (2026-07-30 re-measurement stands), `alpha_s_pi`, `alpha_s_uip`,
  `alpha_s_rlong`, or the `nfa_bar` recursion.
- No parameter value changes anywhere in this workflow; no single-parameter change EVER for
  `alpha_s_nfa`/`theta_nfa`/`nfa_reval` (§5.36/§5.39 joint-decision rulings).
- No RDP edits here (the owed RDP refresh is register §1.-4's, separately tracked).

## 8. Execution gate summary (must ALL hold before any cell is run)

1. B8 unit-class adjudication by a **tracked estimator** (§6), not the existing scratch
   comparator — register §5.36's binding precondition on option (a).
2. Explicit principal sign-off re-opening the joint `(theta_nfa, alpha_s_nfa, nfa_reval)`
   decision (this plan is the instrument, not the sign-off itself).
3. Register re-read at execution time for any ruling issued after this plan was written.
4. Serialised execution only — never concurrent with any other gate/pin/diagnostic run.

## Citation index

`dynare/au_pac.mod:1418/:1424/:1447/:1371` (nfa_reval/theta_nfa/alpha_s_nfa/rho_s
assignments, model_facts), `:3150,3156` (s_gap branches), `:3160-3161` (M6/rho_s
re-measurement + OPEN-QUESTION asymmetry ruling), `:3197/:3203/:3205` (nfa_gdp law),
`:3220` (nfa_bar re-plumb), `:2513` (s_bar permanent trend), `:1408` (theta_rer_com
estimator), `:3199-3201` (kappa_nfa=0). `research/sessions_archive/session_2026-07-27/B_m7_feer.md` — FEER
shares 63.31/78.09/84.25%; false `diag_sgap_loop.m` provenance; never-swept finding; 7.6×
vs `theta_rer_com`. `research/sessions_archive/session_2026-07-30/B_theta_nfa_vs_alpha_s_nfa.md` — comparator
1.1e-4 (UB 3.3e-4); `theta_nfa` data-preferred 0.0130; unsafe-to-recalibrate-alone ruling.
`research/open project issues.md` §4.3/M7 (:1512-1600), §5.21 (:2730), §5.36 (:3691), §5.39
(:3957), do-not-re-litigate boundary (:4066).

## Evidence discipline

Values: [stated] via `model_facts.py` against the FRESH object, verified live this session.
Equations: [stated], re-read from `dynare/au_pac.mod` at the cited lines. §1/§4.1/§5
arithmetic: [computed] from those stated values. Register quotes: [stated] per the register
scout's line-cited extraction. No estimation or sweep cell was run in producing this plan.
