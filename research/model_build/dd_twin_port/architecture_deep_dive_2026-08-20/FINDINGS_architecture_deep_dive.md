# Architecture deep dive — what is carried in what term, and the `ll`/`dd` solve

<!-- model-sha1: d80309afd0d0eab4a64b9939ea978bffd9b7bd2d | repo-head: 73a0898 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->
<!-- (HEAD at time of writing: 20dd1653, register 1.-63 committed; model_object.json FRESH against the live .mod) -->

Executes `research/sessions_archive/NEXT_SESSION_architecture_deep_dive.md`. **Investigation only — `au_pac.mod`
untouched.** All three BK gates re-run fresh this session (`gate_all_regimes.sh`, all PASS,
reports timestamped 2026-08-20 09:46–09:47); every eigenvalue below is re-measured, not quoted.

**TL;DR.** (1) The six drift params were flipped 0 → `g_y` in **one deliberate commit,
`1044d0e2`, 2026-06-07 18:31** — the same evening P0–P3 merged — with the adjudication written in
the commit message; no research doc recorded it, which is why every surviving document says 0.
(2) The conversion went much further than even the scoping doc suspected: a June-18-onward
**Layer-B migration moved 79 endogenous variables onto genuine Dynare
`log_trend_var`/`log_deflator` trending levels**, executing the whole 2026-06-18 plan (driftless
commodity leaves, single-nominal-anchor deflators, expenditure quantities, employment, nominal
aggregates). AUSPAC today is **`ll` dynamics solved in detrended space, wearing a genuine `dd`
representation** carried by Dynare's deflator machinery — bit-identical at every step, all gates
verified. (3) The BK obstacle to *genuine* `dd` (trending cointegration inside the beliefs) is
**R1/R2-only, definitionally**: fresh measurement shows REGIME=0 has a numerically zero lead
Jacobian — no jumpers exist, so no saddle can bind. It still binds the *project* only because the
standing battery requires all three regimes to pass. (4) P3 scaffolding: **KEEP** — it is the
load-bearing seam of the completed representation, not half-built liability. (5) `kappa_inc = 1`
is **deliberate** (FR-BDF unit-MPC theory target, commit `2f0b84bd` 2026-06-23);
`kappa_ih_inc = 0.03` is an **April-vintage never-adjudicated** calibration. Both still violate
the §1.-63 star-leg contract; adjudication framed in §6, decision left to principal. A third,
previously unflagged stationary leg (`alpha_PAYG = 0.10`) sits in `dln_c_star_bar`.

---

## 1. Archaeology — when, in which commit, under what adjudication (scoping §1, §4.3 prerequisite)

All [stated], from `git log`:

| date (2026) | commit | event |
|---|---|---|
| 06-06/07 | — | `ll→dl` REFUTED (VAR transient, not explosiveness); genuine-`dd` conversion found BK-terminal *in the forward regime of that vintage* |
| 06-07 09:09–10:07 | `3a1b4e6a`, `bb580be2`, `01c73a14`, `ff51773a` | Phases 0–3 merged, drift params **at 0**, 12 consumer de-drifts, all bit-identical |
| 06-07 18:31 | **`1044d0e2`** `feat(ecbbase-p0): BGP-drift activation` | **all six `g_*` flipped to `g_y`** + sector potentials to `g_y` + reporting identities `dln_* += g_y` + `g_x=NaN` ordering bug fixed |
| 06-15 | — | `AUDIT_LEVELS_VS_GAPS` (the "62% / gap-model clothing" audit) — written *after* activation but scoring representation, and using the label `kind='dl'` for the de-drifted state (a mislabel, §2) |
| 06-18 | `7782bc77` (core pass), `fb5e0fdb` (ln_C/ln_IB/ln_IH), `5b775a1c` (employment), `e3f47071`/`7065614b`/`3766b337` (level production fns), `e91ef11d`/`772672b4` (nominal P×Q) | **Layer-B**: `log_trend_var`/`log_deflator` migration of supply, quantities, employment, nominal |
| 06-18+ | `e860eb33` (pilot), `e6aa8b9b` (B1 driftless leaves), later LT_P block | the 2026-06-18 deflator/FX execution plan lands (single nominal anchor `pi_ss_au`) |

**The `1044d0e2` adjudication, from the commit message [stated]:** purpose = balanced-growth
consistency of the offline-reconstructed model (exports/deflators already trended while
output/consumption were driftless — an inconsistency, and `g_x` was reading an *unassigned*
`g_world`, i.e. NaN). Ruled **REPORTING-ONLY**: in REGIME=0 the additive drift constants drop from
the Jacobian, the twelve Phase-3 de-drift consumers auto-cancel (`dln_c = Δln_c_level + g_y` then
`yhat_dom` reads `dln_c − g_c`), and the gate proved **bit-identical** IRFs
(`yhat_au −1.4043%@Q11`, `max|eig(T)|=1.0`). So the scoping doc's §1 discovery is resolved: the
flip was deliberate, same-day, gate-proven — but recorded **only** in the commit message. The
resume/workplan docs were frozen hours earlier and archived months later still saying 0, which is
how the `[superseded]` description survived.

**The F3 tension is not a live inconsistency [inferred, from the equations].** F3 (workplan) says
a *genuine `dd` PAC host's* de-drift constant must be its `host_ss = GN·g/(1−ΣAR) ≠ g_y`, and that
using `g_y` over-subtracts. `1044d0e2` set all six to `g_y` anyway — legitimately, because under
the reporting-only design the constant appears **twice with opposite signs** (added in the `dln_*`
reporting identity, subtracted by the consumers), so its *value* cancels and only labels the
reconstruction. F3's arithmetic becomes binding only if a host is ever converted to genuine `dd`
(nonzero-SS forcing); none has been, so no over-subtraction exists today.

## 2. Deliverable (i) — the pinned `ll`/`dl`/`dd` definition table

| label | behavioural host & target | where the drift lives | belief/companion object | growth-neutrality | in AUSPAC today |
|---|---|---|---|---|---|
| **`ll`** (stationary-gap, de-drifted) | both de-drifted, SS = 0; PAC error-corrects two stationary objects | *outside the solve*: offline `+g·t` reconstruction and/or Dynare `LT_*` deflator | `var_model` over stationary gap states (frozen `h_pac_*` literals) | hand-carried: `kappa_c_gn` in-equation or analytic `kappa_pac_*` anchor | **all six PAC blocks' dynamics** |
| **`dl`** (diff-log, ECB-MC App E form) | behavioural equation written in `diff(log X)`, X genuinely trending; companion forecasts a **growth rate** | in the growth-rate equations (nonzero SS) | companion models Δtarget; the `−b0` loading cancels the EC's `+b0·target(−1)` | none needed (growth form) | **mining PAC only** (`kind='dl'`, register §1.-46; h-vector fed the commodity *component* of Δ`ib_m_hat`) |
| **`dd`** (genuine trending levels + BGP) | trending I(1) host cointegrates with trending I(1) target *inside the solve*; growth companions have nonzero SS | in the model (Fix-C: level law cumulates `dln − g`; companions carry `g`) | `trend_component_model` with h-loadings on the coint gap; **minted finite GN** | minted by Dynare's PAC machinery | **no block** (refuted 2026-06-07 for the belief layer); the *representation* achieved via `LT_*` instead |

**Terminology adjudication:** the workplan/resume lexicon above is the authoritative one.
`project_levels_conversion` ("production is `kind=ll`") is **correct**.
`AUDIT_LEVELS_VS_GAPS_2026-06-15.md:14,85` labels the de-drifted state "`kind='dl'`" — that is a
**mislabel** by this table (it describes the `ll` state; ECB-MC's `dl` is precisely the form
AUSPAC does *not* use outside mining). Any downstream doc quoting the audit's label inherits the
error.

**The pinned answer to "is AUSPAC `ll` or `dd`":** AUSPAC is an **`ll`-dynamics model in a `dd`
representation**. 79 endogenous variables sit on 12 `log_trend_var` trend declarations
(`au_pac.mod:1954–2015`): LT_Y(30), LT_P(20, single nominal anchor `pi_ss_au`), LT_RW(9,
driftless real-relative leaves), LT_YEN(7, nominal at `g_y + pi_ss_au/100`), LT_N(3), plus
LT_X/LT_IB/LT_IH/LT_M/LT_W/LT_QNMc/LT_QNMKc [stated, counted from the .mod]. Dynare removes the
trends symbolically, so the solved (detrended) system is the `ll` model — which is why every
migration commit could be, and was, gate-verified bit-identical. The June-15 "62% levels, 80–85%
ceiling, gap-model wearing clothing" score is **superseded** by this sharper statement: the
representation conversion is *complete* (everything meant to trend, trends; what remains
stationary — gaps, rates, shares, beliefs — is stationary by design), and the remaining `ll`-ness
is confined to the **belief layer** (stationary `var_model` companions, no trending cointegration,
hand-carried GN).

**What a `_star` accumulator is, in this frame:** the seam object between the two spaces —
`ln_X_star` re-trends the de-drifted PAC deviation into the LT-attached I(1) level
(`ln_X = ln_X_star + ln_x_level`). The §1.-63 contract (carry `g_*` and nothing else) is exactly
the statement "the seam must be pure representation". The scoping doc's ★ conjecture is confirmed:
"what belongs in a star leg" and "is AUSPAC `ll` or `dd`" are the same question, and the answer is
now explicit — *nothing dynamic belongs in the seam, because the seam is the representation layer*.

## 3. Deliverable (ii) — what is carried in what term, per PAC block

Columns follow the ECB-MC division of labour (scoping §3). All rows [stated] from the live .mod.

| block | the quantity | the economics (target) | the dynamics | trend / GN carrier | reported object | dual-role flags |
|---|---|---|---|---|---|---|
| **c** | `ln_c_level` (:2134) | `c_hat` (:2140): income base `(ln_QN_cyc−ln_QN_g−φ_fo·w·ln_QN_m_cyc)/norm`, rates, PV gap `a_c_pv·(pv_yh−yh_ratio_hat)`, wealth/HtM legs | `b0_c=0.2006`, `b1_c=0.01`, `h_pac_c` / MCE | GN: `kappa_c_gn·(dln_y_star(−1)−g_y)` **in the PAC eq** (:2134). Trend: `ln_C_star`+`g_c` (:2587) on LT_Y | `ln_C = star + level + rent leg` (:2590); `dln_c` (:2353) is what GDP reads | ⚠ `dln_c_star_bar` (:2770) carries **three stationary cumulants**: `kappa_inc·Δpv_yh` (=1, deliberate, §6), `alpha_PAYG·Δtau_PAYG_gap` (=0.10, **previously unflagged**), `alpha_c_r` leg (×0, load-bearing zero). `pv_yh` reaches *reported* `ln_C` twice (damped via `a_c_pv=1` in target; undamped via star) but reaches **GDP once** — `yhat_dom` reads `dln_c`, the walled-off finding of `2f0b84bd`. Mirror broken: 4.3e-04 |
| **ib_nm** | `ln_ib_level_nm` (:2231) | `ib_hat` (:2147): CES capital demand `ln_QN_nm_cyc − sigma_nm·rKB_hat`, user cost via `rKB_hat`←`uc_k_gap` (real WACC) | `b0/b1/b2_ib` + `kappa_pac_ib=0.0763` anchor on the **full forcing term**; `lambda_kacc` Tobin-q accelerator with `theta_kq=0.8255` | GN: `kappa_pac_ib` (analytic, in anchor). Trend: `ln_IB_star`+`g_ib` on LT_IB | `ln_IB = star + ln_ib_level` (:2596); `dln_ib` (:2356) | **CLEAN post-§1.-63**: `dln_ib_star_bar = lambda_hyst·kappa_ib_y·yhat_au = 0` (:2806). Star is pure trend; `Δln_IB ≡ dln_ib` restored |
| **ib_m** | `ln_ib_m_cyc` (EC carrier, :2403) | `ib_m_hat` (:2389): cash-flow `theta_ibm_cf·cf_ibm_gap`, `sigma_ibm=0` (**closed**, §1.-22 tested negative — rate-inert is *intended*), `ln_Leff_cyc` deepening | `b0_ibm` growth-form (`kind='dl'`), h-vector fed the commodity component of Δtarget (F1b) | none needed (`dl` form). Trend: `ln_ib_m_level = lag + dln_ib_m + g_y` (:2401), twin `_cyc` carries the EC | `ln_ib_m_level` on LT_Y | none — mirror exact by construction (9.6e-19). The `+g_y`-in-the-level-law is safe *because* the LT deflator absorbs it in the detrended system |
| **ih** | `ln_ih_level` (:2186) | `ih_hat` (:2192): `ln_Leff_cyc` income (unit-elastic), `a_ih_uc=−0.4966` user cost, `hd_gap` scarcity, `ph`/`pnew` relative-price legs | `b0/b1/b2_ih` + `kappa_pac_ih=0.2373` anchor on the **full AR forcing term** (§1.-53) | GN: `kappa_pac_ih` (in anchor). Trend: `ln_IH_star`+`g_ih` on LT_IH | `ln_IH = star + level` (:2602); `dln_ih` (:2359) | ⚠ `dln_ih_star_bar` (:2813) carries `kappa_ih_inc·Δpv_yh` (=0.03, **never adjudicated** — April vintage `b3e0e992`, no D1/D2 analogue). Two further legs ×`lambda_hyst`=0. Mirror broken: 1.3e-05 |
| **n_nm** | `ln_n_level_nm` (composite :2196) | `n_hat` (:2199): demand, rates, real wage, `dln_pop_bar` | `b0_n` + `kappa_pac_n=0.2027` anchor (promoted §1.-61) | GN: `kappa_pac_n` (in anchor). Trend: `ln_N_star`+`g_pop` (:2605) on LT_N | `ln_N`, `dln_n` | **none — the control.** `dln_n_star_bar` (:2711) is genuine trend growth only (pop, emprate, LFP, nmk trend); inert to `eps_i` at 0.0000, +1.0000% under permanent pop shock |
| **pQ_nm** | `pQ_level_nm` (:2211, a *price* level) | `piQ_hat` (:2121, inflation-gap auxiliary) | `b0/b1_pQ` on the `_cyc` de-drifted companion + `h_pac_pQ_nm` / MCE; `theta_rer` closure on `pcm_aud_level − pQ_level_nm_cyc` | nominal drift `+pi_ss_au` **explicit in the level law** (:2211) + LT_P deflator | `pQ_level`, `pi_au`, CPI chain | none for the trend. Documented seam: realized targets load I(1) `ln_QN`, beliefs load gaps (full regen BK-infeasible, comment :2145) |

**GN-in-two-places check (scoping §3): PASS.** Each block discharges growth-neutrality exactly
once — consumption in-equation (`kappa_c_gn`), ib_nm/ih/n_nm in the analytic anchor
(`kappa_pac_*`), mining not at all (growth form needs none), VA-price via the explicit `pi_ss_au`
drift. No block carries it twice; the star legs carry `g_*` (the BGP drift), which is a different
object from the PAC GN correction and lives in the representation layer. [stated]

**`ib_hat` topology vs ECB-MC (scoping §3): defensible, not porting residue.** The topology
matches (user cost reaches investment once, through the target, damped by the EC speed —
§1.-63's family cross-check). The parameterisation split — gap target at `sigma_nm=0.5366` plus
the `theta_kq=0.8255` Tobin-q accelerator leg vs ECB-MC's unit-elastic level target — is
XM-B1's deliberate construction: with `theta_kq = sigma_nm/(1−alpha_nm)` the long-run user-cost
elasticity of capital is `−sigma_nm/(1−alpha_nm)` *exactly and independently of* `lambda_kacc`,
returning the accelerator to a speed rather than a level lever (comment at :2231). ECB-MC's unit
elasticity is a Cobb-Douglas restriction AUSPAC's estimated CES deliberately relaxes; imposing it
against the estimate would violate the never-impose-against-a-significant-estimate rule.
[stated for the algebra; the design intent is in the .mod comment]

## 4. Deliverable (iii) — the BK obstacle at the current vintage: R1/R2-only?

**Answer: YES, definitionally — with one governing qualification.** Fresh evidence, all three
gates re-run 2026-08-20 (this session, `gate_all_regimes.sh`, ALL PASS):

| regime | forward vars | explosive roots | max\|eig\| | notes |
|---|---|---|---|---|
| **R0 production VAR** | **0** — `backward (max|Jp1|<1e-10): 1` | 0 | **1.000000** (unit roots, bounded) | static resid 1.8e-15; monetary `yhat_au` −0.5789%@Q9, `s_gap` −1.3202%@Q8, fx_ok |
| **R2 HYBRID** | 3 | 3 | **1.093447126** — matches `EIG_PIN.R2` to −2.6e-10 | margin: 40.4% consumed vs verified-determinate point 1.231121 (`determinacy_boundary_report.txt`, 2026-08-07); 13.77% of level left |
| **R1 full-MCE** | 11 | 11 | **2.221536** — pin drift −4.71e-06, in tol | |

- **In R0 the 2026-06-07 root cause cannot bind.** "MCE jumpers + unit-root accumulators = a
  tight saddle" requires jumpers; R0's lead Jacobian is numerically zero [stated, fresh gate].
  BK determinacy is not merely satisfied — the question is not posable. A genuine trending
  cointegration added to R0 would fail (if it fails) as an *explosive backward root or a
  non-reverting IRF*, gated by `max|eig(T)| ≤ 1+1e-6` — a different and much looser wall than the
  forward count-matching condition. The June failures were `n_exp` count mismatches (an extra
  explosive root with no extra jumper), which is an R1/R2-only failure mode.
- **In R1/R2 the mechanism is alive and re-confirmed at this vintage.** The forward regimes carry
  3 and 11 jumpers (the `pv_*` recursions and, in R1, the six MCE-PAC expectations); the HYBRID
  jumper root sits at 1.0934 with 40.4% of the verified margin consumed, and the pin history
  (`check_bk.m:76`) shows it moving with exactly the forward machinery (`beta_uip` jumper via the
  `s_gap↔pv_i_uip` loop; `kappa_pac_n` promotion moving it *down*). The 2026-06-07 verdict — a
  strong trending cointegration pushes a root past the saddle — remains the operative expectation
  for R1/R2; nothing at this vintage weakens it. [stated for the measurements; the verdict
  extrapolation is [inferred] — no trending-cointegration probe was re-run this session]
- **The prerequisite "(a) replace MCE jumpers with VAR-expectation" is already true in
  production.** REGIME=0 *is* the VAR-expectation model, shipped as the default. What the 2026-06
  re-architecture scoping treated as a rebuild has, for the production regime, happened by
  regime selection.
- **The governing qualification:** the obstacle still binds the *project* because the standing
  battery (register §3, item 1) requires all three regimes to pass, and R1/R2 are load-bearing
  products (the regime-comparison table in RDP §11.1, the MCE cross-checks that caught the ih
  anchor sign, §1.-53). So genuine-`dd` beliefs remain blocked **by the decision to keep R1/R2**,
  not by the production solve. Retiring or forking the forward regimes is the only route to
  genuine `dd` — and §5 argues the payoff no longer justifies it.

**§4.1 (where does the saddle bind) is answered en route:** the ceiling is set by the forward
`pv_*`/PAC-expectation block — the jumper roots are the explosive roots, the tightest being the
HYBRID 1.0934 against the 1.2311 verified-determinate probe. The old 1.08708 number is three
promotions stale; the live pins are the numbers above.

## 5. Deliverable (iv) — the P3 scaffolding: KEEP

**Recommendation: KEEP, and stop calling it scaffolding — it is the completed representation's
load-bearing seam.** Reasons:

1. **It is not half-built.** The scoping doc's framing ("half-built scaffolding of a paused
   conversion") is superseded by §1–§2: the representation conversion *finished* (79 LT-attached
   endos; quantities, prices, employment, nominal all trending; the June-18 plan fully executed).
   The six `g_*` params are the growth factors of the live `LT_*` machinery and the offsets in the
   star accumulators and reporting identities. Retiring them means tearing out the trending-levels
   representation, the nominal P×Q block's trend, and the offline BGP reconstruction — for no
   dynamic gain (they cancel in the detrended solve).
2. **"Finish" has no remaining referent on the representation side.** What was left unfinished in
   June — genuine-`dd` beliefs — is refuted for R1/R2 (§4) and would be a re-architecture, not a
   completion of P3.
3. **What it commits us to** (the scoping §4.3 question):
   - **The star-leg contract** (§1.-63): the seam must carry `g_*` and nothing else. Two of four
     expenditure stars still violate it (§6). The contract is a *consequence* of keeping the
     representation — accepting the architecture means finishing its enforcement.
   - **`g_* = g_y` stays**, and F3's `host_ss` arithmetic stays dormant, unless a host is ever
     converted to genuine `dd` (then each block's constant must move to its own `host_ss` — the
     one live safeguard worth recording from the workplan).
   - **The auto-cancel identities are load-bearing**: any new consumer of a `dln_*` must read the
     de-drifted `(dln_* − g_*)` form, and any new expenditure component needs the full triple
     (star + level + LT attachment + reporting identity). The P3 lesson (the completeness critic
     caught 3 missed consumers) is the standing hazard class.
4. **Guard to add (recommended, cheap):** the §1.-63 audit's mirror assert —
   `Δln_X ≡ dln_x` for the seven expenditure components, MATLAB-free off the equation list. It is
   a correctness wall (not a comparator), it operationalises the contract the architecture now
   commits us to, and it would have failed on day one for all three broken stars. Until C and IH
   are adjudicated (§6) it would carry two documented expected-fails — i.e. it doubles as the
   ratchet holding the §6 decision visible.

## 6. The two open star legs — adjudicated (not changed)

**`ln_C_star` / `kappa_inc = 1`: a deliberate theory statement in the wrong layer.**
[stated] Commit `2f0b84bd` (2026-06-23) set `kappa_inc` 0.05→1.0 explicitly as the FR-BDF unit
MPC out of permanent income (wp736 eq59/eq61), simultaneously proving the leg causally inert for
GDP (`yhat_dom` reads `dln_c = Δln_c_level`, never `Δln_C`) — bit-identical in all three regimes.
So this is *not* the §1.-63 slip class: the economics was adjudicated. What was **not** adjudicated
is the placement: the same commit set `a_c_pv = 1` in the *target*, so the identical permanent-income
object `pv_yh` now reaches the **reported** `ln_C` twice — once PAC-damped through `c_hat`, once
undamped through the star — while GDP sees it once. Under the §1.-63 contract the star placement
breaks the mirror (4.3e-04) and contributes to the un-gated `share_E_sum_nom` closure remainder.
The decision for the principal:
- **(A) Exempt C by documented ruling** — declare `ln_C_star` = "trend + permanent income" (an
  FR-BDF-flavoured trend-consumption object), accept that the closure never exactly closes and
  the battery's C row reports a wedge, and record the exemption in the register + the mirror
  guard's expected-fails.
- **(B) Strip to pure trend (the IB treatment)** — family-conformant (ECB-MC houses *all*
  permanent-income content in the target `DE_HH_OCOR`; AUSPAC's target already carries it at unit
  loading via `a_c_yh·a_c_pv = 1`), restores the mirror and closure. [inferred] No economics is
  lost that is not already live in the target — the star leg is a second copy, not the sole home.
  Pin-moving on reported `ln_C`/`ln_CN`/shares ⇒ full §3 battery, principal-gated.
My recommendation is **(B)**, on the §1.-63 family-topology precedent and because (A)'s cost —
a permanently unclosable expenditure identity — is the exact defect class this whole line of work
exists to remove. But (A) is coherent if the FR-BDF trend-consumption reading is wanted; it is a
genuine ruling, not a bug either way.

**Two further legs in `dln_c_star_bar` nobody had flagged [stated, :2770]:**
`alpha_PAYG = 0.10` (cumulates `−0.10·tau_PAYG_gap`, stationary — same contract violation,
fiscal-shock-visible rather than monetary) and the `alpha_c_r` leg (currently ×0 — note
`alpha_c_r = 0` is load-bearing per the register; if it is ever un-zeroed this leg silently
injects a real-rate cycle into the trend branch. A tripwire comment belongs here if (A) is
chosen).

**`ln_IH_star` / `kappa_ih_inc = 0.03`: April-vintage, never adjudicated.** [stated] Introduced
`b3e0e992` (2026-04-11) with the original FR-BDF-style scaffold; no D1/D2-analogue adjudication
exists in git or the register. Immaterial on monetary shocks (−0.9036 vs −0.9053, §1.-63 audit)
but violates the identical contract. **Recommendation: bundle with C** — whichever ruling C gets,
IH follows; there is no independent economics here worth a separate decision (0.03 is a
calibration remnant, not a theory target).

## 7. The "bit-identical" claim, re-tested (scoping §4.4)

The ~20pp "notational de-drifting whose dynamics are bit-identical" claim from the June-15 audit
**survives in IRF space and fails as a statement about the model's full output surface**:

- *Survives:* every conversion commit was gate-verified bit-identical at the time, and this
  session's fresh gates match the pins to −2.6e-10 (R2) — the detrended solve genuinely never
  moved. [stated]
- *Fails:* §1.-63 is the counterexample — the notation (a stray stationary term in a seam object)
  produced a wrong reported level (BI/GDP 6.7 vs 3.39), wrong nominal shares, and a 0.35pp
  closure breach, none of which any bit-identical gate measures, because all of them live in the
  representation layer the gates deliberately ignore. Two smaller instances (C, IH) remain open.
- *Generalisation (the §6 trap, confirmed):* reversion is not the test of a trend leg; the test
  is **cumulate the forcing and ask trend-or-gap** — plus the mirror `Δln_X ≡ dln_x`, which is
  mechanical and should become a wall (§5.4).

## 8. Answers to the scoping doc's remaining §3 items

- `sigma_ibm = 0`: **intended and closed** — mining hurdle-rate sensitivity tested negative at
  §1.-22, reaffirmed §1.-45 follow-ups (register :3663). The user-cost channel reaching 79% of BI
  (`w_ib_nm`) is the ruled outcome, not an omission. [stated]
- ECB-MC's unread endogenous user-cost trend (`DE_T_BU_Y_Q_ITR`): AUSPAC's №1 lesson from it is
  now enforced — post-§1.-63 the star legs carry no user-cost content anywhere. [stated]
- Buried artefacts recovered to scratchpad (session-local, per the scoping §5 warning — **not**
  re-added to the tree): the 245-line workplan, the 186-line resume doc, and the 36
  `scratch_levels` prototypes, from `c8313147^` and `62161e78^` respectively.

## 9. Follow-ups proposed (none executed)

1. **Principal decision** on §6 (A vs B) for `ln_C_star`; IH bundled. If (B): one-line edits at
   :2770/:2813, full §3 battery, re-pin, register entry — the §1.-63 playbook.
2. **Mirror guard** (`Δln_X ≡ dln_x`, seven components) as a pre-commit wall; expected-fails file
   for C/IH until (1) is decided.
3. Consider gating `share_E_sum_nom` (the expenditure closure is still gated by nothing;
   `check_nl.m` walls only the production side).
4. Register: record the `1044d0e2` finding so the drift-activation adjudication finally has a
   home outside a commit message (this doc + a §1.-64 entry).
