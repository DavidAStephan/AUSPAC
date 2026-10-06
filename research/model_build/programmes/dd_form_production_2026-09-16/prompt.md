# NEXT-PROGRAMME PROMPT — a properly specified dd-form production model

**Invoke** in a new Claude Code session opened at `/Users/davidstephan/Documents/AUSPAC` with:

> *read and implement research/model_build/programmes/dd_form_production_2026-09-16/prompt.md*

Written 2026-09-16 at the end of the full-MCE session (register §1.-437 … §1.-451), from the principal's brief of the same day.

**Precondition — check it before anything else.** Run `git status --short | wc -l` and `git log --oneline -3`. This prompt was
written against a tree carrying 161 uncommitted files (batteries L92R…L97B, R64, R65, the row 12.7 revert, register §1.-437…§1.-451)
on top of commit `5b59a3c8`. If those are still uncommitted, **say so in your first message and continue** — do not commit them
yourself (CLAUDE.md), and do not treat "uncommitted" as "absent": the working tree is the state of record.

---

## Your task

Build a **properly specified dd-form production model** for AUSPAC. The dd-form twin (`dd_twin/`) is the starting point and
becomes the production model; the current production model (`dynare/au_pac.mod`, `ll` form) becomes a **read-only feature
reference** — its features are ported, its results are not chased.

The principal's brief, verbatim, is the charter:

> *"a properly specified dd-form production model. The IRFs should be in the same ballpark (but not identical) to comparable
> models, especially PAC ones. The code should follow the basic mechanics of the ECB-MC but extended for forward looking regimes
> (hybrid and MCE). When examining the current production model, we don't need to replicate results/IRFs but we do want to port
> over the features of that model into dd-form (multi industries, demand = supply mechanics, etc.). The only IRFs I insist on getting
> right (to a small degree of precision) are permanent supply shocks — for example, raising population by 1% should increase output
> by 1% in the long run (similar for other components of long-run labour supply). Temporary shocks should have zero long-run impact."*

Work autonomously: decide as provisional rulings recorded in the register, do not pause for review, and finish each phase or
disclose, with measured causes, why it cannot be done. **Do not commit or push unless asked. The human commits.**

---

## 1. The standard has three tiers, and they are not the same kind of test

| tier | what it is | how it blocks | source |
|---|---|---|---|
| **EXACT** | the long-run neutrality walls (§4): permanent supply shocks move output one-for-one with supply; temporary shocks leave every level unchanged | **WALLS** — a failure is a stop, in every regime | the brief's *"only IRFs I insist on"* |
| **BALLPARK** | responses to the standard shock set sit in the range spanned by the comparator class (FR-BDF, ECB-BASE, ECB-(RE)BASE, ECB-MC, MARTIN, DINGO, RSH; PAC models weighted most) with the class-consensus sign | **D2′ plausibility + D3 class sign** are walls (R58, clause 3′); the inside-band count is a **disclosure with no target** | the brief's *"same ballpark, not identical"* |
| **FEATURES** | everything `au_pac.mod` models — the industries, the demand/supply mechanics, the blocks — exists in the dd-form model in ECB-MC form | a **feature list** with an owner per item; absence needs a ground | the brief's *"port over the features"* |

### What this charter supersedes — say so in the register, once, as a ruling

- **§1.-136 / §1.-170's fidelity charter** (*"recreate the production model first"*, IRFs agreeing to a measured solver floor) is
  **retired**. Production parity is no longer a test of anything. The shock battery's TIER-1/2/3 production-parity legs stop being
  cited; the equivalence ledger and Check C's coverage ratchet change meaning (§10).
- **R64's `D2c`** (§1.-448, the production-inherited exclusion) is **moot**: if production is not the benchmark, a cell outside a
  class band is this model's own business whatever production did. Keep it printed; it is no longer the exit test.
- **The declaration `PRODUCTION_READY_DECLARATION_v2.md`** stays as the record of the twin under the old standard. This programme
  writes a new one when it declares.

### What this charter does NOT relax

- The **walls** in the PF harness and gates (W1 guess-independence 1e-8, W2, W3a–e, E2/E3, TIER 1 sign in the monetary exhibits,
  BGP coherence, PILOT, the identity residuals) are correctness assertions, not comparators. They stay.
- CLAUDE.md's coefficient policy: **impose theory targets, estimate speeds and short-run dynamics, calibrate only where unidentified
  and disclose it; never impose a stylised fact against a significant estimate.** The ballpark tier is a *disclosure* obligation, not
  a licence to tune toward a band.
- The two unit classes and the visible `/100` bridges.

---

## 2. Read first (in this order)

1. `CLAUDE.md` — toolchain, unit classes, closed items, walls-block-bands-don't.
2. This file's §4 (the exact standard) and §11 (the decisions you may need to take provisionally).
3. `research/open project issues.md` §1.-437 … §1.-450 (newest first): what landed on L92R…L96B, R64, R65, and how row 12.7 died.
4. `research/model_build/dd_twin_port/dd_twin_three_regime_2026-09-14/PRODUCTION_READY_DECLARATION_v2.md` **Amendment 5** — the L96B model of record.
5. `research/model_build/dd_twin_port/WORKFLOW_dd_twin_THREE_REGIME_PRODUCTION_2026-09-12.md` §3 (the three-regime architecture and the three bounding
   devices) — the harness this programme keeps.
6. `dd_twin/aux/STANDING_CLAUSES.md` v5 (R58–R61) — the plausibility standard that becomes the BALLPARK tier.
7. `research/model_build/dd_twin_port/lean/ROW_12.7.md` — two structural findings any block change must respect (§9).
8. `references/`: ECB-MC wp3119 (Appendix E is the equation listing; §2.1 pp. 13–14 the mechanics), ECB-(RE)BASE WP 2965 (the
   forward regimes and the three bounding devices), FR-BDF wp736 §4 (block by block). Memory files `reference_ecbmc_code_appendix`,
   `reference_ecb_rebase_wp2965`, `reference_peerb_model`, `reference_peera_model` summarise them.

---

## 3. Where things stand (verify every line against the tree before relying on it)

**Branch** `dd-twin/three-regime-declared-2026-09-15`; the tree at the end of 2026-09-16 (L96B model of record, R64, R65, the row 12.7
revert) is expected to be committed before this prompt is run. **Battery of record `dd_twin/L96B.done`**: EXIT CONDITION MET (R58),
D1–D5 PASS in all three regimes; the MCE column runs forward every object production's REGIME=1 runs forward.

**What "dd-form" means here** (the term is the repo's): the Dynare-native PAC layout ECB-MC uses — every PAC host has a long-run
target whose trending component is `kind dd` (carrying the growth-neutrality correction) and whose stationary part is `kind ll`;
expectations are **minted at build time** from a belief companion (`var_model`/`pac_model`, `aggregate()`), not spliced as
literals; the model is solved **deterministically** (perfect foresight for the forward regimes). Production's `ll` form is the
opposite on each count: everything a stationary gap, all steady states zero, `stoch_simul` under Blanchard–Kahn.

**What carries over unchanged** — all of it is infrastructure and none of it is a model claim:

| object | where | keep? |
|---|---|---|
| PF harness: `pf_solve_twin.m`, `pf_solve_ramp.m`, `pf_solve_pereq.m`, `pf_termpe.m`, `pf_uref_twin.m`, `pf_exhibit_setup.m` | `dd_twin/model/` | yes |
| three-regime generation: `build_joint.m` (R0), `build_joint_mce.m` modes `hybrid`/`mce`, `build_joint_pf.m` (PF variant of R0) | `dd_twin/model/` | yes — see §9 for the two call sites |
| the battery `run_step.sh`, its legs, the tokens, the guard sweep (23 checks) | `dd_twin/` | yes |
| the scoreboard `check_three_regime.py` (D1–D5, D2′, D3 ratchet, D2c), pin `three_regime_pin.txt` | `dd_twin/aux/` | yes; D-line semantics change per §5 |
| class bands `dd_twin/parity/class_bands.txt` v2 (5 shocks, 40 banded cells) | | yes; extend (§5) |
| the twin's blocks and their `.mod`/`.m` builders, the belief core, the mint | `dd_twin/blocks/` | yes as the starting model, re-specified block by block |

**The standard shock set today** (the class table's ARM lines): `eps_c`, `eps_i`, `eps_g`, `eps_s`, `eps_pibar_au` (temporary);
`eps_ustar` A (permanent NAIRU −1 pp) and B (decaying); `eps_pop_bar` B (**permanent +1 % on `AU_POP_L`, `AU_NSUP_L`, `AU_LSUP_L`
together** — the brief's population shock already exists); `eps_wdr` (+1 % world demand, permanent); `eps_tot_perm` (+10 % commodity
price, permanent). The exact tier adds arms (§4).

**The labour-supply → potential chain, as wired** (`consumption_joint.mod`; these are the objects the exact tier names):

```
AU_NSTAR_L = AU_NSUP_L + log(1 − AU_UBAR_EFF/100)                      trend employment
AU_ELS_L   = log(1 − AU_UBAR_EFF/100) + AU_EFF_L + AU_LSUP_L            effective labour, efficiency units
AU_YSTAR_L = AU_ELS_L + CES(log AU_K − AU_ELS_L; au_ces_alpha, au_ces_sigma, au_ces_gamma_l)   potential output
```

`AU_POP_L` → `AU_LSUP_L` (participation) → `AU_NSUP_L`; `AU_EFF_L` is the labour-augmenting trend (row 11.26 re-based the wage
block on it); `AU_UBAR` the NAIRU. The non-mining demand gap `AU_YHAT_NM_DEM` is a **pure integrator** (`theta_dem = 0`, locked
a session fence since 2026-08-31, memory `project_dd_twin_theta_dem_lock_2026_08_31`, its permanent park ruled option A at §1.-232; see §11.3) — the first thing the exact tier will test.

**What is measured to be weak, in the new standard's terms** (from the L96B scoreboard and coverage inventory):

- 22 cells on the wrong side of a class-consensus sign (R0 8, HY 10, MCE 4), concentrated in `eps_g` (10) and `eps_tot_perm` (6).
- Coverage 157/377 production equations strictly ported; **61 with no counterpart, 37 of them live** — the economically substantive
  absences are the **NFA/external stock block** (`nfa_gdp`, `tb_gap`, `inc_out_gap`; ledger row 8.1), corporate spreads
  (`i_BBB`, `i_LB_firms`) and energy imports (`m_e`).
- **Nothing in the battery measures a long-run level response.** BGP coherence walls growth *rates* (economy 0.013, sector 0.022,
  transition 0.020 %/q); W3 walls PE-jumper *reversion* under a permanent shock; no leg reads `ΔY(T)` against `ΔY*(T)`. The exact
  tier is unmeasured today, in every regime. That is Phase N0.

---

## 4. THE EXACT TIER — the long-run walls, specified

Every wall is evaluated **in all three regimes** (R0 backward VAR, HY hybrid, MCE full), as a deviation from the no-shock
baseline path, at the terminal of a solve long enough that the terminal condition is the new balanced-growth path.
Measurement: PF regimes at **T ≥ 400** with the terminal pinned to the post-shock BGP (the row-7.5(i)/10.0b fixed-point
terminals already do this for the leads); R0 by deterministic simulation of the compiled backward model to the same T.
**Report the terminal deviation and the deviation at T/2**, so a wall that passes only because the horizon is long shows as a
gap between the two.

Tolerances below are **proposed**; the principal sets them (§11.1). Units: `%` on log levels, `pp` on percent-class objects.

### LR1 — population: supply moves output one-for-one

Shock: `eps_pop_bar` arm B as it exists (`AU_POP_L`, `AU_NSUP_L`, `AU_LSUP_L` +1 %, permanent).

| object | required LR deviation | tol |
|---|---|---|
| `AU_YSTAR_L`, GDP, `AU_N`, `AU_K`, `AU_KB_NM`, consumption, business investment, dwelling investment, imports, every sector's real VA | **+1.00 %** | ±0.02 pp |
| `AU_U_GAP`, `AU_U`, the participation gap, hours gap | 0 | ±0.01 pp |
| inflation (CPI, VA deflator), policy rate, 10-y rate | 0 | ±0.01 pp (annualised) |
| real product wage `AU_RW_L`, real wage per head | 0 | ±0.02 % |
| **real exchange rate, price levels, NFA/GDP, exports** | **a design output, not a wall** — see §11.8 | report |

The last row is the honest one. A 1 % larger economy must place 1 % more output; in a small open economy with a downward-sloping
export demand the real exchange rate depreciates permanently, and the price *level* moves with it. That is economics, not a
neutrality failure. The wall is on real quantities and on the nominal *rates*; the RER and level responses are reported, and
Phase N1 must **state which long-run trade closure it adopts** (§11.8) so the reported number has a prediction to be scored against.

### LR2 — the other components of long-run labour supply, each on its own

| arm (add to the standard set) | shock | required LR |
|---|---|---|
| `eps_part_bar` | participation: `AU_LSUP_L`, `AU_NSUP_L` +1 %, `AU_POP_L` unchanged | as LR1, output +1 % — per head of population, not per worker; `AU_POP_L` untouched |
| `eps_hours_bar` | trend hours +1 % (if the model carries a hours object; if it does not, the feature list gains one) | output +1 %, employment (heads) 0 |
| `eps_ustar` arm A (exists) | NAIRU −1 pp | employment **+1/(1−ū) %** where ū is the baseline NAIRU (state the number), output the same, `AU_U` −1 pp, u-gap 0 |
| `eps_eff_bar` | labour-augmenting efficiency `AU_EFF_L` +1 %, permanent | output **+1 %**, real wage **+1 %**, employment 0, `AU_K` +1 % |

`eps_eff_bar` is the one that separates "the model scales with heads" from "the model scales with efficiency units": under a
labour-augmenting trend the real wage must rise one-for-one and employment must not move. If it moves, the wage block is still
reading a productivity object with capital deepening in it (row 11.26's finding, §1.-445).

### LR3 — temporary shocks leave every level unchanged

Arms: every temporary shock in the standard set (`eps_c`, `eps_i`, `eps_g`, `eps_s`, `eps_pibar_au` if it is temporary in this
model, `eps_ustar` arm B). Wall: **every level object** — real quantities, price levels, the real exchange rate, the real wage —
**and every stock ratio** — `AU_K` against its BGP, NFA/GDP, government debt/GDP — returns to baseline: |Δx(T)| ≤ 1e-3 of that
object's own peak response, and ≤ 1e-4 absolute in log/fraction units, whichever is larger.

⭐ **This wall is the one that will find the missing closures, by construction.** A temporary shock changes the current account for
a while; unless something brings NFA back (an RER response to the NFA gap, a consumption response to net foreign income), NFA/GDP
shifts permanently and so does the consumption level. That is ledger **row 8.1** (the NFA stock and FEER leg), absent today.
Likewise government debt needs a stabilising tax or spending rule, and the capital stock's return to its BGP ratio is what
`theta_dem`'s closure decides. **LR3 does not permit these to stay parked.** `lambda_hyst = 0` (closed) is now *required* by this
wall rather than merely allowed.

### LR4 — a permanent nominal shock leaves every real level unchanged (recommended; principal's call, §11.2)

Arm: `eps_pibar_au` as a **permanent** target shift (+1 pp). Wall: real quantities, unemployment, the real wage, the real exchange
rate and real rates unchanged at T; inflation +1 pp; the policy rate +1 pp (Fisher). ⚠ The register carries a ruling on the
*production* model (**§5.47**, "inflation-target Fisher wiring — ruled not worth doing 2026-08-14") that a permanent target shift is permanently expansionary there
and should be **left**, because no family precedent forces a Fisher closure. Under this charter the question is different — a
*properly specified* model — and I recommend adopting LR4 with ECB-BASE eq.(48)'s intercept form `ibar = (i_ss − pi_ss) + pibar`
as the sanctioned closure that ruling itself names. Adopt or decline in the register; do not leave it unstated.

### How the walls are wired

A new battery leg **`run_lr_probe.m`** → `dd_twin/probes/lr_neutrality_report.txt`, one table per arm per regime, terminal and
half-horizon deviations, and a pin `dd_twin/aux/lr_pin.txt` (MEASURED class). The scoreboard gains **D0 — LONG-RUN NEUTRALITY**
above D1: PASS only when every LR wall passes in every regime; a NEW failure is a KILL; a standing failure is OPEN with its owning
row. Self-test it with synthetic tables before it scores anything real (the repo's rule: a guard that has never been seen to fail is
not evidence). The BGP coherence probe stays as the growth-rate companion.

---

## 5. THE BALLPARK TIER — what "same ballpark" means and how it is scored

Keep the scoreboard's D2′ and D3 exactly as R58/clause 3′ define them:

- **D2′ plausibility (wall):** no cell with |x| > 3× the band's far edge; no wrong sign against an AGREE consensus at ≥ 100 % of the
  nearer edge (R59 immateriality below that).
- **D3 class sign (wall, ratchet):** where the class agrees on a sign, the model agrees in every regime; a sign the stage *loses*
  is a kill (clause 3′, R50 lobe rule, R54 negligibility).
- **D2 inside-band count:** printed, pinned, **no target**. The 80 % figure is retired with the fidelity charter. A fall is disclosed
  and adjudicated in the landing verdict, as now.
- **D4 anticipation** (10-y and FX impacts decline with the announcement horizon under the forward regimes) stays a wall for HY/MCE.

**Extend the class bands** as the feature port adds shocks: today `class_bands.txt` v2 covers five shocks. The exact tier's arms
(`eps_part_bar`, `eps_hours_bar`, `eps_eff_bar`, permanent `eps_pibar_au`) need rows too — for the *transition* (peak, timing),
since their long run is fixed by §4. Transcribe from the same sources with the same `[vec]/[read]/[stated]` provenance as v2, in
`D_cross_model_irf_comparison.md`. Where the class does not publish a leg, the band is `NA` and the cell is unscored; do not invent one.

**Retire, explicitly:** the production-parity shock battery (`run_shock_battery.m`, TIER 1/2/3 against `au_pac.mod`'s certificate)
as any kind of evidence. Keep it runnable for one more battery so the retirement is measured against a token, then drop it from
`run_step.sh` and note the ruling. Same for `run_equivalence_battery.m` and Check Z's DEFECT count, whose object was equation parity.

---

## 6. THE FEATURE TIER — what is ported, and the form each takes

The coverage inventory (`dd_twin/aux/coverage_inventory.csv`, Check C) is the starting list, **re-read as features rather than
equations**: a production equation is "covered" when the dd-form model carries the economic feature it implements, in ECB-MC form —
not when it reproduces the equation's coefficients. Group the 377 by feature; each feature gets one ledger row with an owner, a
form, and a status. Absence needs a ground: **DATA-BLOCKED** (the series does not exist and a documented search failed) or
**OUT-OF-CHARTER** (a documented ruling by the principal), never "expensive" or "low weight" (§1.-170's doctrine, kept).

The features the brief names, and the ECB-MC form each takes:

| feature (from `au_pac.mod`) | dd-form / ECB-MC form | notes |
|---|---|---|
| **multi-industry supply**: mining (commodity-driven, capacity), non-mining market, non-market public (O+P+Q), dwellings (production of rent), agriculture | per-industry CES potential with **trend labour supply** (not actual employment) and **actual capital** (peer AU models practice); industry-own investment PAC with Tobin-q/user-cost target; sector deflators as markup-over-ULC PACs | the twin has all five in some form; the port is to *one* consistent template |
| **demand = supply mechanics**: demand-determined output in the short run; a demand gap; supply pins the long run | the ECB-MC closure — output is the demand identity, the gap enters prices/wages/employment, and the gap **closes** (the LR walls require it, §11.3) | the twin's `AU_YHAT_NM_DEM` integrator with `theta_dem = 0` is the object to re-specify |
| **six PAC demand hosts** (consumption, business inv ×2, dwellings, employment, VA price) + wages | PAC with a theory target, growth-neutrality correction, expectation term switched by regime | in place; re-derive targets under §7 |
| **belief layer** — expectation companions | `var_model` per host, minted at build; insulated (block-exogenous, ECB-MC's device) | in place; **a companion equation may not read non-members** (§9) |
| **financial block** — policy rule on the unemployment gap, EH 10-y (Form A), UIP, term premium, corporate spreads | ECB-MC financial block; term premium VAR in every regime (device C) | spreads absent — port |
| **external block** — NFA accumulation, income balance, trade balance, RER/FEER anchor | ECB-MC/FR-BDF stock-flow with a stabilising RER response | absent — **forced by LR3**, row 8.1 |
| **fiscal block** — spending rules, taxes, transfers, debt with a stabilising rule | ECB-MC fiscal rules | partly in; debt rule needed by LR3 |
| **trade** — exports/imports with competitiveness levels (row 3.5), energy/non-energy split | FR-BDF eqs 88–91 | energy split absent |
| **labour supply** — population, participation, hours, NAIRU trends | exogenous trend objects the LR arms shock | hours object may be missing (LR2) |

---

## 7. ARCHITECTURE — ECB-MC mechanics, extended to three regimes

Every behavioural block is written to one template, and the template is what makes the LR walls hold block by block:

1. **A long-run target from theory**, written so it is **homogeneous of degree one in the scale objects** (potential output,
   permanent income, world demand, population). This is LR1 at the block level: if every target scales, the model scales. Targets
   are *imposed* (CLAUDE.md), with the source cited (FR-BDF §4.x table / ECB-MC App. E line / ECB-BASE eq.).
2. **A PAC dynamic equation** for the host:
   `Δx_t = Σ_k a_k Δx_{t−k} + b·(x*_t − x_{t−1}) + E_t[expectation term] + growth-neutrality correction + res_x`, speeds and
   lags *estimated* per block (`pac.estimate.nls`), the `res_*` add-factor on every equation (ECB-MC's forecaster device).
3. **The expectation term by regime**, chosen at build time, never by preprocessor flag:
   - **R0**: the minted h-vector from the block's companion `var_model` (ECB-MC's shipped setting);
   - **HY**: financial forward (EH 10-y, UIP), real-side PACs on the companion — ECB-(RE)BASE's reference benchmark;
   - **MCE**: the m=1 model-consistent recursion on the target's *change* (`PE_MCE_*`), permanent income and wage slack forward,
     referenced to the drive-OFF no-shock path where a level baseline would otherwise be priced (R62).
4. **The three bounding devices**, kept as walls of the architecture: **(A)** the trend is pulled out of every present-value sum —
   forward operators act on stationary gaps only; **(B)** no direct real-rate Euler channel in spending (`alpha_c_r = 0` stays);
   **(C)** term premium VAR-based and the foreign block exogenous in every regime.
5. **Naming and units**: variables UPPERCASE, parameters lowercase (ECB-MC's machine-checkable rule — adopt it for new objects);
   percent-class and fraction-class objects never coupled without a visible `/100` or `*100`; the ECM-target naming stays as the
   repo's seven adjudicated conventions (Check M — the O-prefix rename was rejected and stays rejected).
6. **Solution**: deterministic — PF for HY/MCE with the ramp/fixed-point terminals in place; the compiled backward model for R0.

**The old production model's role.** `dynare/au_pac.mod` is read for *what* it models and *why* (its comments carry the design
record), and for target values where CLAUDE.md's policy says impose. Its estimated speeds are **not** carried; they are re-estimated
in the block pipeline. Its IRF certificate is **not** a comparator. It stays read-only.

---

## 8. PHASES — neutrality first, then features, then estimation

The exact tier is the only exact requirement and it constrains the closures everything else sits on, so it comes first. Each phase
is a ladder of rows under the working rules of §9; each row is one build, one adjudicated fix, then land or revert.

### Phase N0 — MEASURE the exact tier on the L96B model (no model change)

Build `run_lr_probe.m`, the D0 line and its self-test; run one battery. Output: the first `lr_pin.txt`, with every LR wall's state
per regime. This is the baseline every later row is scored against. **Do not fix anything in N0.** Expected findings, to be
confirmed rather than assumed: LR1 fails where the demand gap does not close; LR3 fails on NFA/GDP and on any object `res_carry`
holds; LR2's `eps_eff_bar` is the discriminating arm for the wage block.

### Phase N1 — LR1/LR2: supply moves output one-for-one

The supply side and the closure. Candidate rows, ordered by what N0 shows: the demand-gap closure (`theta_dem`, §11.3); investment
targets scaling with potential (so `AU_K/AU_YSTAR` returns to its BGP ratio); the trade/RER closure (§11.8); the wage block under
`eps_eff_bar`; a hours object if LR2 needs one. Exit: LR1 and LR2 PASS in all three regimes, D2′/D3 not degraded, every harness
wall green.

### Phase N2 — LR3: temporary shocks leave no trace

The stock-flow closures: the NFA block with a stabilising RER response (row 8.1 in its ECB-MC/FR-BDF form), the fiscal debt rule,
and whatever N0 shows still parked. Exit: LR3 PASS in all three regimes on every temporary arm.

### Phase N3 — LR4 and the nominal side (if LR4 is adopted, §11.2)

The Fisher closure, the anchoring parameters under the three regimes, `eps_pibar_au` as a permanent arm. Exit: LR4 PASS; D2′/D3
hold; E2/E3 and D4 anticipation hold in HY/MCE.

### Phase F — the feature port

Work the feature list of §6, one feature per row, in reach order: the external block (already forced by N2), corporate spreads,
the energy import split, then the per-industry template consolidation, then anything Check C's re-read lists as ABSENT-live.
**Every feature row is scored on D0 first**: a feature that breaks a long-run wall does not land, however faithful to `au_pac.mod`.
Exit: no ABSENT-live feature without a DATA-BLOCKED or OUT-OF-CHARTER ground.

### Phase E — estimation and the ballpark

Re-estimate speeds and short-run dynamics block by block on the final structure (the block pipeline does this; the belief
companions are re-minted after). Re-transcribe class bands for the added arms. Exit: D0 PASS; D2′ and D3 PASS in all three
regimes; the inside-band count and every OUTSIDE cell's cause disclosed; every guard in the sweep PASS or by-design.

### Phase D — declaration and cutover

A new declaration from a battery token; the RDP §11 twin table and text regenerated (Check TT/U/I/P); the cutover ruling (§11.6)
recorded; `dynare/au_pac.mod` banner-marked as the feature reference.

---

## 9. How to work (each line was paid for; the last five this week)

- **One `.mod`/harness change per row, through an `apply_<row>.py --root <path>`** with every anchor asserted exactly once. `--root` is
  required: a `__file__`-resolved script run from the real tree while smoke-testing a clone edits the real tree
  (`feedback_apply_script_clone_path`). Snapshot touched files to `research/model_build/dd_twin_port/lean/snap_<row>/` first.
- **Smoke-test on a scratch clone before every battery**: `rsync` the repo (with data, without `.git` and `dynare/au_pac/`), apply,
  run `run_pilot.m` (~5 min; it rebuilds blocks → joint → PF → MCE) and inspect the compiled `.mod`s. Row 12.7's first form was
  refused by the preprocessor in the smoke, not in a battery.
- **Delete the tokens a battery will write before launching it** (`pilot_gate_report`, `pf_*`, `class_table_report`, …). A report's
  mtime is the only proof its leg ran. L97A's PF leg died and left no token; had the L96B tokens been in place, five reports would
  have sat there looking like passes.
- **Battery:** `zsh dd_twin/run_step.sh <TAG>` (~100 min; the class-table leg alone ~75 with the current arm set — more once §4's
  arms are added). Tags continue from `L98`. Wait with `until [ -f dd_twin/<TAG>.done ]`, never on a sleep. Kill only your own
  MATLAB pid.
- **Read the `.done` token, then the class-table diff cell by cell against the previous battery of record** (the 192-cell
  comparison), before any sentence about what moved. Equal counts hide offsetting moves.
- **Compare every number you are about to call a finding with its baseline first.** "354 maxit messages" was normal (L96B had 857);
  "the class table is running long" was half-done. A number is a finding only relative to the battery before it.
- ⭐ **Pre-registration names every shock a change can reach.** A change that adds a READ of a variable reaches every shock that
  moves that variable. Row 12.7 added a read of `AU_RW_L`, pre-registered only `eps_g`, and was killed by `eps_pQ_nm` — which shocks
  `AU_PQ_NM`, which is *in* `AU_RW_L`. Before the build: list the new reads, list the arms that move each, predict the sign on each.
- ⭐ **A companion (`var_model`) equation may not read non-member variables** — Dynare refuses the block. The belief companion and the
  live behavioural equation are separate objects by construction; a live-equation change goes at the joint-model level after
  `aggregate()`, and the companion is re-minted, never hand-edited to match.
- ⭐ **Every post-`aggregate()` rewrite goes through one function called at every `aggregate()` site.** `build_joint.m` and
  `build_joint_pf.m` aggregate independently; a rewrite applied to one leaves the PF variant with a different endogenous set
  (`pf_phase0_probe: endogenous sets differ`, L97A). `dd_twin/model/apply_live_n_target.m` is the pattern.
- **Verify a landed change reached the COMPILED model** by grepping `dd_twin/model/consumption_joint*.mod`; never trust a green PILOT.
- **Walls block, bands do not.** Exit per phase is stated in §8; the ratchets (D0, D3, EDGE2X, the pins) kill on a NEW failure only.
- **Records per row:** `research/model_build/dd_twin_port/lean/ROW_<id>.md` with the prediction *before* the battery and the adjudication line by line after;
  one register entry (`research/open project issues.md`, next number after §1.-450); the ledger row
  (`research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md`, `check_workflow_status.py` must PASS, id added to
  `SYNTHESIS_AND_WORKFLOW.md`); evidence under `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_<id>_<TAG>/`.
- **After a landing, pay the re-pins**: `repin_check_u.py --apply` plus the README §6.2 line by hand; `check_three_regime.py --repin`;
  `make_twin_regime_table.py` then `check_twin_regime_table.py`; `freeze_parity_record.py --refreeze --register=…`; then
  `zsh dd_twin/aux/run_guard_sweep.sh`. Checks Z and Q are by-design disclosures until §5's retirement lands.
- **Stop rule:** one build plus one adjudicated fix per row, then REVERT from the snapshot (verify the bytes) and disclose the
  measured cause. Net-positive does not excuse a ratchet loss.
- **`dynare/` is read-only**, except for a REGIME=0 compile a probe restores.
- **Do not re-derive what is measured.** Row 11.20 (trade targets on levels), 11.24 (floor stall), 11.26/11.27 (wage basis, CES
  normalisation), 10.2m (referenced forward slack), 12.7's two findings — build on them.

---

## 10. Guards — keep, retire, add

| guard | action | why |
|---|---|---|
| U, V, R, C, W, TT, I, O, MJ, MF, PP, SD, BR, D, F, B, H, X, Y, L, S, T, A | **keep** | none depends on production parity |
| **C (coverage ratchet)** | **re-base**: the inventory stays, the ratchet becomes the §6 feature list (`COVERAGE >= 157` of equations → `ABSENT-live features with no ground = 0`) | the object changed from equations to features |
| **Z (equivalence DEFECT count), the shock battery, the equivalence battery** | **retire** after one measured battery (§5) | production parity is not a standard |
| **Q (pin freshness)** | keep; re-adjudicate its 30 hard-stale pins once Z is gone | most of its stale set is Z's |
| **D2c / R64** | keep printed, drop from the exit line | moot under the charter |
| **D0 (long-run neutrality), `lr_pin.txt`, `run_lr_probe.m`** | **add**, with a self-test, in Phase N0 | the exact tier has no instrument today |
| **class bands for the new arms** | **add** with provenance | §5 |

---

## 11. Decisions the principal owns — take each provisionally, record it, flag it in the report

1. **LR tolerances.** Proposed in §4 (±0.02 pp on the 1 % quantity responses, ±0.01 on rates/gaps, 1e-3-of-peak on LR3).
   *Recommendation: adopt as proposed; tighten after N0 shows the solver floor.*
2. **LR4 — monetary superneutrality as a wall.** *Recommendation: adopt*, with the ECB-BASE eq.(48) intercept as the closure; the
   production-model ruling that declined it was about a model this charter retires.
3. **The `theta_dem = 0` lock, and §1.-232's option A** (the demand gap's permanent park accepted as a production-shared property).** LR1 requires the demand gap to close. *Recommendation: reopen it in
   Phase N1 under this charter, with the ground that the lock was taken for the `ll` model's determinacy budget, which the PF
   solution does not have.* Row 11.25's measurements are the starting evidence.
   ⚠ CLAUDE.md's "load-bearing" item is `alpha_c_r = 0`, not this lock; the lock was a session fence, and §1.-232 a ruling about a
   model whose results this charter no longer chases.
4. **Which closed items carry.** `lambda_hyst = 0` — now **required** by LR3, keep. `alpha_c_r = 0` — bounding device B, keep.
   `theta_cost = 0`, `kappa_nfa = 0`, `beta_s_tot = 0.0003`, `lambda_rw_lvl = 0.055`, `b_fill_n = 0`, `a_to_stamp = 1.50`, the +1 PV
   restriction, the insulated belief VAR, the hand-rolled m=1 recursion — *recommendation: the structural ones (insulated VAR, m=1,
   +1 PV) carry as architecture; the numerical ones are re-derived under the new specification and the old ruling is cited, not
   re-litigated.* ⚠ `kappa_nfa = 0` cannot survive LR3 as it stands: the NFA block needs a live loading.
5. **Check C's meaning** (§10). *Recommendation: as stated.*
6. **The cutover criterion** — when the dd-form model becomes "production" (the model the RDP describes, `model_facts.py` reads,
   forecasts run on). *Recommendation: at Phase D, on a declaration token showing D0 PASS in all three regimes and the feature list
   closed; until then `au_pac.mod` stays production and the twin's RDP section stays the twin's.*
7. **Seeding from `au_pac.mod`.** *Recommendation: theory targets and unit-elasticity impositions are carried with their source cited;
   speeds, lags and belief companions are re-estimated/re-minted; no IRF number is carried.*
8. **The long-run trade closure under a permanent supply expansion** (LR1's reported row). Options: (a) long-run PPP — the RER is
   stationary and the extra output is absorbed domestically plus by world demand at unchanged relative prices (exports scale only if
   the export target scales with domestic supply, which is not FR-BDF's form); (b) FR-BDF/ECB-MC — exports depend on world demand
   and competitiveness, so a supply expansion depreciates the RER permanently and the NFA/FEER anchor pins its level.
   *Recommendation: (b); it is the family's form and it is what an NFA closure (N2) needs anyway. State the predicted RER sign and
   order of magnitude before N1's first build.*
9. **The horizon and terminal for the LR measurement** (T, and how the post-shock BGP is pinned). *Recommendation: T = 400 with the
   fixed-point terminals; report T/2 beside T so horizon dependence is visible.*

---

## 12. Records this programme writes

- **Register:** one ruling entry at the start (the charter, the retirements of §1/§5, the decisions of §11 as taken) — one number,
  cited thereafter; then one entry per row as now.
- **A new driver** replaces `WORKFLOW_dd_twin_THREE_REGIME_PRODUCTION_2026-09-12.md` for phases and exits — this file is the prompt,
  the driver is the ledger's authority. Banner-mark the old driver as superseded for exits, kept for the architecture §3.
- **STANDING_CLAUSES v6:** R58/clause 3′ unchanged; D0 added; the 80 % count and D2c retired from the exit; the production-parity
  retirement.
- **`research/model_build/dd_twin_port/lean/ROW_<id>.md`** per row, prediction first.
- **Memory:** one project file at the end of each session, and one feedback file per procedural lesson that cost a battery.

---

## 13. Done means

A declaration written from a battery token that states, per regime (R0, HY, MCE):

1. **D0 PASS** — LR1, LR2, LR3 (and LR4 if adopted) at the stated tolerances, with the terminal and half-horizon deviations printed;
2. **D2′ and D3 PASS**, D4 anticipation PASS in HY/MCE, every harness wall green, the inside-band count and every OUTSIDE cell's
   cause disclosed;
3. **the feature list closed** — every `au_pac.mod` feature present in ECB-MC form, or absent on a DATA-BLOCKED / OUT-OF-CHARTER
   ground named in the ledger;
4. the cutover ruling recorded, and `dynare/au_pac.mod` banner-marked as the feature reference.

Report what landed, what reverted with its measured cause, and every §11 decision you took provisionally.
