# FINDINGS — P47 (constructibility inventory) + P48 (consumption fidelity port)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: IN FLIGHT (e74c964f62c3 -> post-port) | repo-head: c81d1a27 (WORKING TREE DIRTY, deliberate) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 -->

Chain: P47 inventory → §1.-136 ruling (FULL FIDELITY FIRST) → P48 consumption port.
Status: **P48 battery IN FLIGHT** — this memo accretes as legs settle; the completion state
is recorded at the end.

## F1 ⭑⭑⭑ (P47) THE COMPANION PORT IS MORE FEASIBLE THAN THE DRIVER ASSUMED

`CONSTRUCTIBILITY_INVENTORY.md`. Today-shares of companion expectation weight: mining 98.4 %,
ib_nm ~87 %, employment ~85 %, consumption ~64 %, housing ~60 %, pQ ~54 %. §1.-134(5)'s "the
income ratio has no constructible twin counterpart" was true of the **law**, not the **state**
— `AU_YH_RATIO` exists, h-loaded, under the §1.-51 reduced-form law. Three named objects
(non-mining output gap, tax gaps, industry VA gaps) carry nearly every blocked point.

## F2 ⭑⭑ (P48) PRODUCTION'S BELIEF c_hat AND LIVE c_hat READ DIFFERENT INCOME OBJECTS

Found deriving E2. The **belief** companion's `c_hat` law (`aux_consumption.mod var_c`) loads
the **industry gap combo** with `a_c_y`; the **live** `c_hat` (`au_pac.mod:2140`) loads
`(ln_QN_cyc − ln_QN_g − φ_fo·w_qn_m·ln_QN_m_cyc)/norm_c_inc` — a **de-drifted POTENTIAL
level**, a different object. The twin adopts the belief form for both roles (the dd trend
`AU_HH_OCOR_L` is the twin's carrier of the permanent-income level content). Production's
expectation channel (h) only ever saw the belief form, so the h-side port is exact on this
leg; the live-target-side difference is disclosed in the block report.

## F3 ⭑ (P48) THE `structural` FLAG IS THE TRIANGULAR-A0 IDIOM, AND ONLY THE DESIGN2 UNITS KNEW

Dynare's `var_model` refuses contemporaneous endogenous RHS ("non-structural VAR") —
production's belief VAR is triangular-A0 (contemporaneous slack in the rate law, Okun in the
u law). The design2 units already carried the fix: `var_model(..., structural, ...)`. Now in
the estimable block too.

## F4 ⚠⚠ (P48) A HEAD-OF-CHAIN BLOCK DRIVER REBUILDS `dbase_updated` AND SILENTLY DROPS EVERY LATER BLOCK'S SERIES

`consumption.m` loads `dbase.mat` and **saves** `dbase_updated.mat`; all twelve later block
drivers load `dbase_updated` and re-save. Running the consumption driver **alone** produced a
`dbase_updated` missing the later blocks' series, and `twin_baseline` then died inside
`equation.evaluate` with `dseries::subsasgn: Can only assign dseries object` — an error
message pointing nowhere near the cause. **A single block driver is not a unit of re-run; the
chain is** (`run_pilot.m`). Same family as §1.-90's `pe_eval_names` lesson, one level up.

## F5 (P48) `pe_eval_names.m` EXTENDED — the §1.-91 contract held

The block gained a `pac_target_info` component (`pe_c_tau`), so the one factored list gained
one name. The §1.-90 death this list exists to prevent showed up first as F4's crash, in the
probe that ran before the list was extended.

## F6 ⭑⭑⭑ (P48) THE MINT TOOK: CROSS-STATE h IS NONZERO — §1.-97's MEASUREMENT IS RETIRED FOR THIS BLOCK

First mint off the ported companion (block report, pre-battery): the rate component loads
`AU_Y_GAP` at +0.416, the inflation component at +0.603, the u component at −2.077
(percent-class state, ×100 scale), the yh component carries its own chain, and the new tau
channel mints at +0.143 with `a_c_PAYG = −0.2387` on the target. Every previous twin h-vector
had **exactly zero** in every one of those cells (§1.-97). P48-A confirmed before the battery.

## F7 (P48) NATIVES ARCHIVED, PORTED TAGGED

`au_ecm_pac_consumption` +0.1293375707 → **+0.2006** (b0_c), `au_hh_cor_pac_L1` −0.0985291850
→ **+0.01** (b1_c), `b3_c*AU_Y_GAP` leg added (+0.0265), `b2_c` NOT added (0, closed negative
2026-08-18 — asserted in the driver, so a future reopening fires the assert rather than
silently porting). Natives archived in `consumption_block_report.txt` under `ARCHIVED NATIVE`.

## F8 ⭑⭑ (P48) THE NEW TAU COMPONENT NEARLY SHIPPED INSIDE CHECK J'S NAMED BLIND SPOT — CAUGHT BEFORE THE GATE RAN

The first tau implementation gave `AU_TAU_PAYG_GAP` a zero historical series ("unobserved,
disclosed"). WALL 6's contribution metric is `|w·h|·std(state)` — a zero-history state scores
**exactly zero** and the wall would have had to fail or be exempted. That is precisely Check
J's stated limit (*"the coefficient is fine but the state never moves"*), about to be
instantiated by the very port meant to close such holes. Fix: the state's history is built
recursively from **production's LIVE law** (`rho_tau_PAYG·τ(-1) + alpha_tau·Y_GAP(-1)`, zero
innovations) on the twin's Y-gap data — the `AU_YH_RATIO` construction. Bonus: the live
stabiliser law itself is now PORTED into the joint via the Zimic rename idiom (companion
mints off the belief AR; the joint runs the live law) — the earlier "belief form adopted"
disclosure is retired.

## F9 (P48) WALL 6'S BLOCK TABLE IS A CONSUMER OF THE BLOCK'S PARAMETER NAMES

`pilot_gate.m`'s `llblocks` row for consumption named the retired weight parameters
(`a_c_i`, `a_c_pv_*`) and died inside `pval`. Updated to the `au_c_tw_*` names **and extended
with component7 (tau)** — the wall now checks six components where it checked five. Same
consumer-side coupling class as battery items 7–8 in production's CLAUDE.md. Also updated:
`fragility_probe.m` ARM_A, `brake_loop_probe.m` RATE.

## F10 ⛔⛔ (P48→P49) THE BELIEF INCOME LEG IN THE LIVE TARGET BLEW UP EVERY SHOCK — AND F2 HAD SAID SO BEFORE THE RUN

P48's first parity pass: PARITY 1 TIER-1 STRUCTURAL MISS (consumption falls −2.4 % @Q20 then
explodes to **+3.35 % @Q60**, dragging the business-investment and dwelling signs false),
PARITY 2 and 3 WALL FAILURE (GDP **−6.96 % on a spending increase**), CUTOVER WALL FAILURE.
One root: E2 put the **belief-form** income combo (0.926·AU_Y_GAP) into the **live** target,
creating a demand feedback production does not have — production's live `c_hat` income leg
reads de-drifted **potential**, which is F2 of this very memo, written before the
implementation and then not honoured by it. ⭑⭑⭑ **A finding recorded in prose does not
protect the code written an hour later; only a structural separation does.** The P49 fix IS
that separation: the mint sees the belief target, the joint gets a live target via the Zimic
rename idiom (`au_c_tw_y_live` = pv chain only), which is production's own live/belief split.
**No wall was touched at any point — the walls were right and the specification was wrong.**
The live potential-level income leg (`ln_QN_cyc` ↔ de-drifted `AU_YSTAR_L`) is stage-5 named
work.

## F11 ⭑⭑⭑ (P49) THE CENTREPIECE MEASUREMENT: THE PORTED COMPANION HALVES THE CONSUMPTION PHASE GAP — §1.-125's CLASS (C) IS BROKEN

With the corrected live/belief split, all four parity legs land:
`PARITY 1 … TIER 1 STRUCTURAL PASS; TIER 2 PHASE MISS; 7 of 7 TIER-3 COMPARATORS OUTSIDE
BAND` (token text identical to the sealed baseline) · `PARITY 2 … ALL WALLS PASS` ·
`PARITY 3 … WALLS PASS` · `CUTOVER PACKAGE … ALL WALLS PASS`.

The monetary consumption leg, the §3 centrepiece readout:

| | frozen (diagonal companion, native speeds) | ported (P48/P49) | certified production |
|---|---|---|---|
| peak | −0.617 % @ **Q30** | −0.993 % @ **Q18** | −0.728 % @ **Q10** |
| magnitude vs certified | 84.8 % | 136.5 % | 100 % |

**Phase: the gap halves** (20q late → 8q late) — §1.-125 measured the diagonal configuration
as *(C) unreachable at any EC speed in range*, and the ported companion + ported b0_c reaches
Q18: **the phase verdict was a property of the companion, not of the dd form.** (P49-D
answered.) **Magnitude: overshoots now** — |log error| worsens (0.165 → 0.311) while phase
improves; the expectation channel strengthened more than production's balance. Honest mixed
result, recorded as measured.

## F12 ⭑⭑ (P49) WALL T5b RE-DERIVED TWICE, NEVER WIDENED — AND THE FINAL RESIDUAL IS THE PROOF

The port added the second contemporaneous term the GDP-identity wall's exact reference had
ever met (`b3_c`; the first was the dwelling accelerator, per the wall's own prose). Two
refinements were needed: the consumption coupling itself, then the **impact response of
potential** (`AU_KB` carries contemporaneous investment, so the mining jump moves
`AU_YSTAR_L` at Q1 and the b3_c leg reads `gy − dYSTAR(1)`). Wall at 1e-9 throughout;
final |diff| = **1.277e-13** — a reference that lands twelve orders inside the wall is a
derivation, not a fudge.

## F13 ⭑⭑ (P49) THE STALLED-BUT-CORRECT NEWTON CLASS, FOURTH INSTANCE — INSIDE `pf_solve_fp`'s LOOP

The PF phase-2 probe crashed (`Unrecognized field name "termPE"`) on the HISTORICAL fixed
point: the inner Newton **stalled** (`d.ok = false`, Dynare prints "Failed to solve") while
its **relative residual passed the 1e-10 correctness wall** — provable from the report itself,
because the `relres` assert directly above the crash line had passed. `pf_solve_fp`'s loop
read `~d.ok` and discarded a correct solve. §1.-116 named the class (*d.ok is the STOPPING
rule, d.relres the CORRECTNESS test*), §1.-117 adopted it for the ramped path — the fp loop
was the remaining site. Fixed: a stalled-but-correct inner solve continues; neither-ok-nor-
correct still returns early. `TOL_REL` and every wall untouched. After the fix the full PF
battery returns its baseline tokens: PHASE-0 PASS · PHASE-2 PASS · PF PARITY TIER-1 PASS,
8/8 TIER-3 outside · E2/E3 ALL WALLS PASS · PF GATES WALLS MISS — MEASURED, ATTRIBUTED.

## F14 (P49) RB3A NOW KILLS AT K0, NOT K2 — A PINNED HISTORICAL PROBE MEETING AN EVOLVED MODEL

`rb3a_probe`'s K0 leg compares the generated MCE joint against its own frozen pre-extension
copy (`before/model/`); the §1.-136 port legitimately changed the joint, so the ladder kills
at K0 before reaching the economic rung. The §1.-101/§1.-108 VERDICT — option (b) permanent,
for a measured reason — is a RULING and stands; the probe is a pinned historical experiment,
not a re-runnable gate. The sealed token changes `KILL at K2` → `KILL at K0`, named at
re-freeze.

## CLOSING STATE (2026-08-24, register §1.-137)

**Executed to completion.** PILOT GATE ALL PASS (WALL 6 now six consumption components incl.
tau, ratio 0.418 off an honest constructed history) · PARITY 1 TIER-1 PASS (token byte-identical
to baseline) · PARITY 2/3 + CUTOVER PASS · PF battery all five tokens at baseline · shock
battery and attribution moved as pre-registered (phase miss 71→69, T3 82/83, unattributed
25→23) · guards T/U/V/W/X/Y at expected states (X's transient S4 rise 94→100 adjudicated in the
pin, derived not asserted) · Check U's four stale-prose sites corrected or [superseded], its S1
registry re-pointed · RDP S02/S11 refreshed (131/82/48/264; 5/69/82; pop +0.829; the §1.-136
port disclosed), paper rebuilt, Check P/I PASS · **unseal → re-freeze → re-seal executed;
ten of eleven verdict tokens byte-identical; the one change (RB3A K2→K0) adjudicated as F14;
Check W PASS on the re-sealed record.** Full accounting: register §1.-137.
