# DECISION RULE P68 — SUPPLY: world demand into MARKET POTENTIAL (`kappa_xq`), the theta-zero closure

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 91b5d7b4 | written: 2026-08-24, BEFORE the run -->

**PRE-REGISTERED BEFORE THE RUN.** Protocol `REORDER_RULE_R3.md` §2; order R4 §3 as amended by
`PROBE_P67A.md` §4.

## §0 BASELINE = THE P67B TREE, `DEFECT 27` (twin `d62d3438fb25`)

## §1 SCOPE — DELIBERATELY THE PORTABLE HALF, AND THE OTHER HALF IS NAMED

The ledger gives the supply row three objects. **P68 ports ONE of them**, and says why the others
are not in scope rather than quietly omitting them:

| object | in P68? | why |
|---|---|---|
| `kappa_xq` — world demand into non-mining POTENTIAL (`UP-supply-wdr`) | ✅ **YES** | fully portable: every input exists in the twin (`AU_WDR_L`), every constant is compiled, and it owns the `eps_wdr` legs outright |
| **C-4 — the NAIRU's law**: `AU_UBAR` is an exogenous LEVEL where production's `u_star_gap` is `rho_ustar`-AR | ⛔ **NO** | ⚠ **§1.-76's CIRCULARITY RESULT BINDS.** The twin's NAIRU re-enters potential through the labour-supply term at CES weight `1 − alpha_nm` = 0.65, and §1.-76 MEASURED that the Okun construction then collapses onto `u* = u`. Porting an AR law onto a gap-identified NAIRU does not make it structural — it makes the circularity dynamic. **This needs a ruling, not a port**, and it is the register's oldest open supply debt |
| C-5 — the population double-carry | ⛔ NO | a twin-side wiring question (§1.-96), independent of production's equations |

**Scoping a step down is a decision, so it is recorded as one.** P68 is NOT "the supply block";
it is `kappa_xq`, and the supply row will still carry C-4 and C-5 after it lands.

## §2 THE OBJECT — `au_pac.mod:2425`, `:2469–2472`

```
ln_wdr_dd  = ln_wdr_dd(-1) + (dln_wdr - g_world)                       (:2470)  de-drifted, SS = 0
ln_wdr_cap = rho_wdrcap*ln_wdr_cap(-1) + (1-rho_wdrcap)*ln_wdr_dd      (:2472)  gradual absorption, LR gain 1
dln_y_star_nm = ... + kappa_xq*((1-chi_wdrcap)*(dln_wdr - g_world) + chi_wdrcap*(ln_wdr_cap - ln_wdr_cap(-1)))
```
`chi_wdrcap` = **1** (compiled), so the live form is the GRADUAL one and the contemporaneous
branch is dead. Potential's GROWTH gains `kappa_xq × the absorption state's growth`, so its LEVEL
gains `kappa_xq × ln_wdr_cap`.

**The twin.** `AU_YSTAR_L` is built as a LEVEL from the CES (`supply/model.inc:17`), so the leg is
added to the level directly — no cumulation needed and none invented:

```
AU_WDR_DD  = AU_WDR_DD(-1) + (diff(AU_WDR_L) - au_g_world/100)
AU_WDR_CAP = au_rho_wdrcap*AU_WDR_CAP(-1) + (1 - au_rho_wdrcap)*AU_WDR_DD
AU_YSTAR_L = <CES as now> + au_kappa_xq*AU_WDR_CAP
```
`kappa_xq` 0.24, `rho_wdrcap` 0.9, `g_world` = `g_y` 0.75 — all READ from `model_object.json`,
never typed. **Units:** `AU_WDR_L` is a log level (fraction) and `g_world` is %/q, so the one
visible bridge is `/100`; `kappa_xq` multiplies a log-level deviation into a log level, 1:1.
Two new declared states, histories built in `data/build_dbase.m` from `AU_WDR_L` (the P60 rule:
declare the state, never an inline deep lag).

## §3 WHY THIS IS THE `eps_wdr` OBJECT
`CURRENT_IRF_PINS.txt`'s own `eps_wdr` note and §1.-58 A6: production routes a permanent
world-demand boom into POTENTIAL as well as into exports, which is why it opens almost no output
gap. The twin routes it only into exports, so the same shock opens a large gap. This is the
"theta-zero closure" and it is the whole of `UP-supply-wdr`.

## §4 PREDICTIONS
- **P68-A** chain + PF walls PASS. ⚠ `WALL T7` is expected to MOVE — it reads the no-shock
  projection's gap LEVEL and this changes potential's path; its §1.-157 ruling stands either way.
- **P68-B** PF PHASE-2 PASS (no number).
- **P68-C** the `eps_wdr` legs move: **gdp, unemployment_rate/gap TOWARD certified** (a smaller
  twin gap), and `supply` falls from 6. **Direction predicted, magnitude not.**
  ⚠ **WHAT WOULD FALSIFY IT:** if the `eps_wdr` gap legs do not shrink, `kappa_xq` is not the
  closure and §3's reading is wrong — recorded as such.
- **P68-D** dims +2 endo (`AU_WDR_DD`, `AU_WDR_CAP`), +3 params.

## §5 KILL CLAUSES (R3 §2): K1, K2, K4, K6.


## §6 AMENDMENTS — written after passes 1-2 and BEFORE pass 3

Both passes were KILLED at K1/K2 (`PILOT GATE: FAIL`, PF PHASE-2 `relres = Inf on AU_RW_L`), and
**neither kill was the economics — both were the twin's objects not being production's objects.**

1. ⛔ **THE DE-DRIFTING RATE MUST BE THE TWIN'S OWN, NOT PRODUCTION'S `g_world`.** Production's
   `ln_wdr_dd` is SS = 0 BY CONSTRUCTION because its `dln_wdr` has SS = `g_world` exactly. The
   twin's `AU_WDR_L` has no such guarantee: under the §1.-84 `'bgp'` default `twin_baseline`
   projects it at the twin's OWN derived `g_y* = g_EFF(terminal) + g_LSUP`. Pass 1 de-drifted
   with production's `0.0075` against a projected **0.005189**, leaving a permanent **−0.23 %/q**
   drift that compounded through potential into `AU_PROD_TR` and diverged the seed. Production
   **imposes** `g_world = g_y`; the twin's faithful analogue is its own `g_y*`. Now derived in
   `supply.m` from the SAME saved dbase `twin_baseline` reads, by its exact formula, so the two
   are ONE object and cannot disagree (cross-checked against `build_dbase`'s copy: diff 0.00e+00).
2. ⛔⛔ **AND THE LEG CARRIES A DEVIATION, NOT A LEVEL — the asymmetry is real.** Pass 2 still
   failed, at **WALL 1 replication 1.023e+01 on `AU_U_GAP`**, because `AU_YSTAR_L` is built BOTH
   in the data bridge and by the model equation and they now disagreed by this term. Measured:
   accumulated over the sample `AU_WDR_CAP` reaches **0.972**, which at `kappa_xq` = 0.24 is
   **23 LOG POINTS** of extra potential — history's world-trade growth ran far above the twin's
   BGP rate for decades (the register's own note: full-sample 1.092 %/q vs a trailing half of
   ~0.758). ⭑ **Production's potential is MODEL-GENERATED, so the capacity leg is part of how it
   is built; the twin's potential is MEASURED — a CES fitted to actual capital and effective
   labour — so whatever world-demand capacity effect the sample contains is ALREADY INSIDE it.**
   Carrying the level would double-count it AND re-baseline every block estimated against the
   current `AU_Y_GAP`, which the §1.-136 ruling defers. The states are therefore **zero across
   history and evolve from launch**. ⚠ **IRF parity is unaffected and that is why this is legitimate
   rather than convenient**: an impulse response is a difference between a shocked and a base run,
   so any common level cancels — which is precisely what P68 is measured on.
   ⚠ **DISCLOSED LIMIT:** the twin's kappa_xq leg is therefore a deviation-from-launch object where
   production's is a level. The two agree on IRFs and do NOT agree on the level of potential.

## §7 ⛔ P68 IS KILLED AT K1 AND REVERTED — five passes, and the finding is a PRECONDITION

Evidence `p68_killed/` (`p68_code.patch` = the full reverted diff, and the pass-5 reports).
`dd_twin/blocks/supply.{mod,m}` and `dd_twin/data/build_dbase.m` are restored to the P67B tree.

**Pass-by-pass, and NOT ONE kill was the economics:**

| pass | wall | cause |
|---|---|---|
| 1 | `PILOT GATE: FAIL`; PF `relres = Inf on AU_RW_L` | de-drifted with **production's** `g_world/100` = 0.0075 against the twin's projected **0.005189** — a permanent −0.23 %/q drift compounding through potential |
| 2 | same | fixed the rate; still failed |
| 3 | ✅ every wall — **and the leg was INERT** | `AU_WDR_DD`/`AU_WDR_CAP` were not in `supply.m`'s **cherrypick** list, so `aggregate()` resolved `AU_WDR_CAP` as EXOGENOUS from the dbase (zero). `eps_wdr` legs came out **BIT-IDENTICAL** to P67B |
| 4 | `WALL 1 = 2.055e-01 on AU_U_GAP` | leg live; history zero contradicted the state's own law |
| 5 | chain ✅ **ALL PASS**; PF historical fixed point **5.981e-06** | the residual fixed history; trend-OFF still diverges |

## §8 THE FINDING — `kappa_xq` HAS A PRECONDITION R4's SCOPING DID NOT KNOW ABOUT

**Production's `ln_wdr_dd` is SS = 0 BY CONSTRUCTION because its `dln_wdr` has SS = `g_world`
EXACTLY. The twin's `AU_WDR_L` has NO single rate with that property**, and every failure above is
that one fact arriving from a different direction:

- its **historical** mean drift is ~**1.09 %/q** (the register's own AU_WDR_L note);
- its **projected** rate under the §1.-84 `'bgp'` default is **0.519 %/q**;
- under **trend-OFF** it is held **FLAT**, i.e. 0.

No constant satisfies all three. Concretely, and each measured rather than argued:
1. de-drift at production's 0.75 → the projection drifts (**pass 1**);
2. de-drift at the twin's `g_y*` and let history follow the law → `AU_WDR_CAP` = **0.972**, i.e.
   `kappa_xq × 0.972` = **23 LOG POINTS** of extra potential → `WALL 1 = 1.023e+01` (**pass 2**);
3. force history to zero → the law contradicts the data → `WALL 1 = 2.055e-01` (**pass 4**);
4. give the identity a residual → history replicates and the CHAIN GOES FULLY GREEN, but the
   **trend-OFF** leg holds `AU_WDR_L` flat so `diff − g_y*` = `−g_y*` every quarter, the state
   drifts without bound, and the PINNED historical fixed point misses at **5.981e-06** (**pass 5**).

**P68 is therefore blocked on §1.-84's COMMON-TREND work being incomplete**, which the register
already discloses in twin_baseline's own words — *"the export share stops drifting BY
CONSTRUCTION, which is what a BGP requires and exactly what a world-trade forecast is not."*
Until `AU_WDR_L` has ONE rate across history, projection and the trend switch, this leg cannot be
installed without either widening a wall or special-casing the trend switch inside a model
equation. **Neither is acceptable, so the step is killed rather than forced.**

⭑ **AND THE PART THAT IS WORTH KEEPING REGARDLESS:** pass 3 **passed every wall while doing
nothing at all.** `PILOT GATE: ALL PASS`, PF PHASE-2 1.482e-15, phase attribution 25/25 — and the
`eps_wdr` legs were BIT-IDENTICAL to P67B because the coefficient multiplied a state wired as
exogenous-and-zero. **That is CHECK J's OWN NAMED BLIND SPOT, live** (*"it catches 'the
coefficient is orders of magnitude too small' and NOT 'the coefficient is fine but the state never
moves'"*). Only the PRE-REGISTERED FALSIFICATION CLAUSE separated "landed" from "landed and
inert". **A green token set is not evidence that a port did anything**, and this is the session's
cleanest demonstration of it.

## §9 WHAT P68 SHOULD BE WHEN IT IS RE-ATTEMPTED
Not this leg first. Either (a) complete §1.-84's common-trend work so `AU_WDR_L` has one rate —
which is a baseline decision for the principal, not a port — or (b) drive the capacity state from
the SHOCK rather than reconstructing it from `AU_WDR_L`'s level, which requires `shock_defs`'
`eps_wdr` arm to carry a second instrument and is therefore a K6-adjacent harness change. Both
are decisions; neither is a coefficient.
