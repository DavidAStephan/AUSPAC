# PREREG — T16 / STAGE 8a: PORT `pv_yh` INTO THE TWIN

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 04b25960 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->

<!-- twin: endo 329 (aux 65) | exo 115 | param 686 | mod_sha1 c46eba2835d6 | REGIME=0
     COVERAGE 133/377 = 35.3 % | repo-head e260fca1 (clean) | written 2026-09-01 -->

Authorised by §A of `research/sessions_archive/NEW_SESSION_PROMPT.md` (the principal's third instruction,
2026-09-01) as the session's first stage. Written BEFORE any model edit, per §B.

---

## §1 WHAT WAS MEASURED FIRST, AND WHY IT CHANGES THE STAGE

STEP 1 was report-only linear algebra over the compiled model object. Three scripts, all in
`research/model_build/dd_twin_port/t16_2026-09-01/`. **The driver named a design fork; the measurement dissolves it.**

### 1.1 CONTROL P1 — production's literal is exactly reconstructible `[stated]`

`pv_yh` (`au_pac.mod:2753`) is a 15-leg literal. Reconstructing it from production's own
insulated belief VAR (`au_pac.mod:2074-2109`) plus the companion-only laws
(`aux_consumption.mod` `var_piQ`/`var_pi_m`/`var_dln_pcom`/`var_pibar_au`/`var_yh`) as

        w' = (1 - beta_c) e_yh' (I - beta_c F)^-1 F ,   F = A0^-1 A1 ,   beta_c = 0.95

reproduces **all fifteen coefficients to max |diff| = 4.899e-13** — i.e. to the rounding of the
12-decimal literal in the `.mod`. `T16_STEP1_route_P.txt`.

⭐ **This control can visibly fail and it discriminates**: the same computation with `var_yh`'s
non-mining weight taken as the compiled `w_qn_nm = 0.5830` instead of the satellite's
`w_qn_nm = 0.6043` (= compiled `w_qn_nm + w_qn_ag`) is **off by 1.27e-03 / 2.66 %**. So the
control simultaneously *settles which weight convention production used* — it is the satellite's,
agriculture folded in — rather than assuming it.

A closed-form pre-check on the dominant leg, needing no matrix at all:
`(1-beta)*rho_yh_aux/(1-beta*rho_yh_aux) = 0.153374953520` against the literal's
`+0.153374953520` (|diff| 2.2e-13). That fixes the **timing convention**: production's
`pv_yh_t = E_{t-1}[P_t]`, the PV formed on the belief companion's *t-1* information set.

### 1.2 ⭐⭐⭐ THE DESIGN FORK IS NOT A FORK

The driver put a fork: **(a)** copy production's literal (maximal fidelity, but not internally
consistent with the twin's own companion) vs **(b)** re-derive from the twin's core (consistent,
but not production's numbers).

**ROUTE T runs (b) and it returns (a)'s numbers.** Building the same object from the twin's own
15-state belief core (`belief_core_eqns.inc` + `belief_core_vals.inc`) plus `AU_YH_RATIO`'s
companion law (`consumption.mod:~470`), converted to production units through the core's own
visible bridges, reproduces the literal to **max |diff| = 4.899e-13 on all fourteen legs the twin
can carry** — `sum|diff|` = 4.0e-12 = **0.0000 %** of `sum|coef|`. `T16_STEP1_routes_TC.txt`.

⇒ (a) and (b) are the same numbers. **§1.-136 FULL FIDELITY FIRST and internal consistency do
not trade off here**, so the stage takes the literal and the choice costs nothing. This is the
first fork in this programme dissolved by measurement rather than adjudicated. The reason is
structural, not luck: the twin's belief core is a *faithful port* of production's belief VAR, and
Check B is what has been holding it there.

### 1.3 WHAT THE TWIN RUNS TODAY, PRICED

`consumption.m:265-277` builds a **hand-made 7-state** companion `[YH Y U I ILAG PI TAU]` — a
P48-era object that **is not the twin's belief core** — and collapses the PV into four
`au_c_tw_*_live` parameters. Compared against production **in its own convention and with Check
B's own unit bridges** (`T16_STEP1_route_C.txt`):

| | ROUTE C | production (t-dated) | error |
|---|---|---|---|
| `yh_ratio_hat` | 0.195706205844 | 0.195706205844 | +0.00 % |
| `b_yhat_nm` | 0.066682614981 | 0.045542913884 | **+46.4 %** |
| `b_u_gap` | −0.019897266299 | −0.031725371215 | **−37.3 %** |
| `b_i_gap` | −0.002318140272 | −0.001642415157 | **+41.1 %** |
| `b_pi_au_gap` | 0.000271911539 | 0.000192650824 | **+41.1 %** |

plus **11 states it cannot see at all = 13.822 % of the PV weight mass**, of which
`b_yhat_dw_gap` alone is 6.62 %.

And separately a **timing** gap: `consumption.m` uses `wpv = (1-b) e'(I-bF)^-1` (no trailing `F`),
the *t*-dated PV, where production's literal carries the trailing `F`. On the own-AR leg the two
differ by exactly `1/rho_yh_aux = 1.2759984688` — verified to 10 digits, which is what identifies
the discrepancy as a convention and not an error.

⚠ **A correction to my own first cut, recorded rather than quietly fixed:** an earlier run of this
comparison put ROUTE C's `u` weight against the literal *without* the ×100 percent→fraction bridge
and *across* the timing convention, and printed a "167× under-load". Both were my errors. The
bridged, convention-matched number is **−37.3 %**. Trap 40 and trap 42, in one line, on my own work.

---

## §2 MECHANISM `[stated]`

With `a_c_yh = 1` and `a_c_pv = 1` (both compiled), production's `c_hat` income block

        + yh_ratio_hat(-1)*a_c_yh + a_c_yh*a_c_pv*(pv_yh(-1) - yh_ratio_hat(-1))

**collapses algebraically to exactly `pv_yh(-1)`, weight 1.0.** So porting `pv_yh` replaces the
twin's five collapsed weight-parameters with one state at unit weight — a *simplification* of the
twin, not an addition.

`pv_yh` has exactly three production readers: `c_hat` (`:2140`), `dln_c_star_bar` (`:2770`),
`dln_ih_star_bar` (`:2813`). Its steady state is **0** (`au_pac.mod:3531`, "gap model").

---

## §3 THE EDIT

**3.1 New endogenous `AU_PV_YH`** in `dd_twin/blocks/consumption.mod`, joint namespace, FRACTION
class (the class of `AU_YH_RATIO`), SS = 0. Production's coefficients verbatim, every cross-class
bridge VISIBLE (trap 40), bridges taken from Check B's own adjudicated `BRIDGE_CONST`:

    AU_PV_YH = +0.153374953520*AU_YH_RATIO(-1)
             + 0.047939909352*AU_YHAT_NM(-1)
             - 0.033395127595*(AU_U_GAP(-1)/100)          // twin PERCENT / prod FRACTION
             + 0.022209168407*AU_YHAT_DW_GAP(-1)
             + 0.007222000817*AU_QM_GAP(-1)
             + 0.006295684247*(AU_YHAT_US(-1)/100)        // twin PERCENT / prod FRACTION
             + 0.005754057174*AU_YHAT_NMK_GAP(-1)
             + 0.004584151597*AU_G_GAP(-1)                // FROZEN varexo — see 3.3
             - 0.001728858060*AU_I_GAP(-1)
             + 0.000202790341*AU_PI_GAP(-1)
             - 0.000246045400*(AU_S_GAP_LAG(-1)/100)      // twin PERCENT / prod FRACTION
             + 0.000046643678*(AU_S_GAP(-1)/100)          // twin PERCENT / prod FRACTION
             + 0.000001455582*(100*AU_DPCOM(-1));         // twin FRACTION / prod PERCENT

**3.2 The live target loses the collapse.** `AU_HH_TARGET_tmp` (`consumption.mod:587`) drops
`au_c_tw_yh_live*AU_YH_RATIO + au_c_tw_y_live*AU_YHAT_NM + au_c_tw_u_live*AU_U_GAP` and the PV
components of `au_c_tw_i_live`/`au_c_tw_pi_live`, and gains `+ 1.0*AU_PV_YH`. The DIRECT legs
(`direct_i = a_c_i/100`, `direct_pi = a_c_pi/100`, `au_c_tw_tau`) stay — they are `c_hat`'s own,
not the PV's. The 7-state `F`/`wpv` block in `consumption.m` is **retired**, and with it the last
reader of the collapsed `bel.w_qn_c_sum = 0.9787` that drops agriculture (`consumption.m:87,352`).

⚠ **The BELIEF target `AU_HH_TARGET` (`:562`) MUST NOT gain this.** Production's companion `var_c`
has no PV collapse — `a_c_yh*yh_ratio_hat(-1)` and nothing else. Confusing the two cost register
§1.-173 two reversals.

**3.3 THREE LEGS ARE REFUSED, EACH CITING AN EXISTING UPHELD RULING** (trap 58 — the refusal is
the finding, not an obstacle to route around):

| leg | share of `sum|coef|` | refusal |
|---|---|---|
| `b_g_gap` → live g state | **1.620 %** | `frozen_states_pin.txt:17` — the bridge question is **incommensurable between two PRODUCTION objects** (`g_dem_gap` PERCENT vs `b_g_gap` FRACTION) and reopening it "needs a RULING ABOUT PRODUCTION, which is READ-ONLY". ⇒ the leg is written against the **frozen varexo `AU_G_GAP`**, which *is* the `b_g_gap` slot in production's own units and needs **no bridge choice**. It contributes exactly 0 (Check F: a frozen state contributes 0.000e+00 to any IRF) but keeps production's shape and auto-activates if the slot is ever unfrozen — trap 11's idiom, both objects exist. |
| `pi_m` | 0.002 % | joint-model `AU_PI_M` is a **varexo whose zero is NOT `pi_ss_au`**, so the literal's deviation form `(pi_m(-1) − pi_ss_au)` has no faithful joint reading: writing it injects a CONSTANT −2.95e-06 into an equation whose SS must be 0 (`au_pac.mod:3531`). Refused for 0.002 % of mass. `frozen_states_pin.txt:18`. |
| `piQ` | 0.0001 % | DATA blocker — `belief_core_decl.inc` names it: the twin's `AU_PQ` is `au_cpi`, not a non-mining VA deflator. |

⇒ **coefficient mass written = 99.998 %; mass that can MOVE = 98.378 %.** Both are reported;
Check F's F2 exists to keep exactly that distinction visible.

**3.4 ⛔ THE STATES READ ARE LIVE, NOT BELIEF — INHERITED, NOT INTRODUCED.** Production's `pv_yh`
reads the insulated `b_*` states; the twin's joint model carries none (Design II keeps the core
mint-only, Check C NC4). So `AU_PV_YH` reads the twin's LIVE states of the same name. This is
**exactly what the collapse it replaces already does** (`au_c_tw_*_live` multiply live joint
states), so the port inherits the substitution rather than creating it — but it is named here and
it is why §5 adjudicates PARTIAL.

---

## §4 PREDICTIONS, WITH BANDS

| # | prediction | band | kill |
|---|---|---|---|
| P1 | block check compiles; `AU_PV_YH` endogenous in `consumption_joint.mod` (NOT varexo — Check F's F3 leak) | binary | fails ⇒ fix wiring before any battery |
| P2 | `AU_PV_YH` SS = 0 to 1e-12 | \|SS\| < 1e-12 | a nonzero SS ⇒ a constant leaked in; STOP |
| P3 | `diff_legs` **MOVES** — this is the first stage in four to change a live channel | 10-60 of 136 legs move | 0 legs move ⇒ the port is not wired; >60 ⇒ over-reach, attribute before proceeding |
| P4 | consumption IRF income channel **weakens on impact and lengthens**: today's collapse over-weights `b_yhat_nm` +46 % and is one information lag early; the port removes both | sign: impact \|response\| DOWN | impact response UP ⇒ mis-signed bridge; STOP |
| P5 | the three walls stay PASS (0.013 / 0.022 / 0.020) | walls | any FAIL ⇒ STOP per §B |
| P6 | Check F's F2 `c` row INERT % **rises** (a second frozen-`g_gap` reader) | rises from 0.45 % | it is a ratchet MONOTONE DOWNWARD ⇒ **expect Check F to FIRE**; adjudicate in the pin with the reason, never silence |
| P7 | dims move: `endo 329 → 330` +1 (`AU_PV_YH`), plus Dynare aux for `AU_G_GAP(-1)` (lagged exogenous) | +1 endo, +0..1 aux | a bigger move ⇒ read what else was created |

**CONTROL C-T16a (must FIRE).** Assert in `consumption.m`, against the COMPILED PRODUCTION model,
that `a_c_yh == 1` and `a_c_pv == 1` — the identity the whole port rests on (§2). Wire it to
`error()` when either moves. It must be shown to fire: run it once with a deliberately perturbed
value and record the abort.

**CONTROL C-T16b (must FIRE).** Re-derive the 13 written coefficients from the compiled belief-VAR
parameters at build time (§1.1's construction) and assert each against the literal to 1e-11. A
hand-typed literal that silently drifts from production is precisely the staleness this repo's
dominant failure mode produces; this makes the reasoning re-run on every build rather than
go stale. Show it firing by perturbing one parameter.

**CONTROL C-T16c.** `AU_HH_TARGET` (the BELIEF target) must NOT contain `AU_PV_YH` — a code-only
regex assertion (rule 19), built by CONCATENATION not `sprintf` (trap 56).

---

## §5 ADJUDICATION, AND IT DISAGREES WITH THE DRIVER

The driver's acceptance says "COVERAGE 133 → 134 for `pv_yh` itself". **On the pin's own
definitions that is wrong and I am not taking it.** `coverage_map_pin.txt`'s rule is *"PARTIAL —
some of production's terms only; the missing ones are named in the note"*. Three of fifteen terms
are missing (§3.3) and the states read are LIVE where production's are BELIEF (§3.4).

⇒ **`pv_yh | AU_PV_YH | PARTIAL`. COVERAGE STAYS 133.**

⭐ **This costs the stage nothing it was actually for.** The closure method
(`FINDINGS_T9_BLOCKER_STRUCTURE.md` §1) counts a row reachable once every equation-read is
adjudicated `PORT`/`PARTIAL`/`DDFORM` — **`PARTIAL` counts**. So the six unlocked rows still
unlock, and `dln_ih_star_bar` (`coverage_map_pin.txt:408`, blocked on this ONE leg) becomes
reachable. The G24/`beta_ct` retry is unaffected.

---

## §6 ORDER, AND THE STOPPING RULE

Fixed by `S9_REESTIMATION_SCOPE.md` §2.3: **STAGE 8a port → `beta_ct` re-land (G24) → only then**
any re-estimation of the consumption tilts. This prereg covers the port only; the `beta_ct` retry
is a separate prereg written after the battery, on measured ground.

Block check BEFORE the battery (§B). Battery tag **T16A**. `equivalence_legs.csv` snapshotted
BEFORE the edit. STOP per §B on a wall FAIL, an unpredicted sign flip, PILOT bit-identity broken,
or a new PF abort that resists one attribution pass.

**NOT TAKEN, recorded:** re-deriving the PV live from the twin's core each build (Route T) instead
of writing the literal — it returns the same numbers to 5e-13 (§1.2) and would add a build-time
matrix inversion for nothing; C-T16b gets the same protection at no runtime cost.

---

## §7 RESULTS — SCORED IN `STOP_REPORT.md`

Battery **T16A** ran on the state this prereg describes. **The ladder STOPPED under §B**: P4's kill
clause fired (monetary consumption leg −1.299119 → −1.338689 @Q18, i.e. `|response|` UP where this
prereg predicted DOWN) and a NEW PF abort appeared (`PF PHASE-2 PROBE: FAIL`, attributed to a
knife-edge threshold crossing, not to the model).

Full scoring, attribution and the ask to the principal: **`STOP_REPORT.md`** in this directory.
Headline: P1 ✅ · P2 ✅ (SS exactly 0, measured) · P3 ⚠ missed (115/136 legs, 0 sign flips,
0 verdict transitions) · P4 ❌ kill fired · P5 ✅ · P6 ⚠ missed · P7 ✅.
