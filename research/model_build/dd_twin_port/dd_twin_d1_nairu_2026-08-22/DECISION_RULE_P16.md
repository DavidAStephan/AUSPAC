# DECISION RULE P16 — PASS 16: THE CONVENTION FLIP. `res_carry` `'none'` → `'hosts'`, `res_window` 1 → 12.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a98d2179 (CLEAN) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

Register §1.-114 → the ⛔ ruling → here. **`DECISION_RULE_H.md` clause 1 IS RULED.** The principal,
2026-08-23, on the `NEXT_SESSION_dd_twin_convention_ruling.md` memo:

* **course (a)** — **`hosts`/12 ships**, as a pre-registered re-pinning pass;
* **WALL T7 is NOT re-scoped** — leave the wall exactly as written.

This is the **second** default this chain has changed (the first was `TOL_REL`, §1.-112) and the
**third** attempt at this particular flip (§1.-106 killed on a mis-attribution, §1.-107 killed on
LEG B). Production untouched. Nothing committed.

---

## §0 Three corrections to the driver memo, stated BEFORE the run rather than discovered after

The memo `research/sessions_archive/NEXT_SESSION_dd_twin_convention_ruling.md` is the input to this pass. Three of its
statements do not survive contact with the artefacts, and each changes what this rule may assume.

**§0.1 — the memo's §3 caveat 3 is PAID.** It reads *"`TOL_REL` = 1e-13 is uncommitted. Every PF
number above depends on it."* The tree is **clean at `a98d2179`**, which carries §1.-110..-114
including `TOL_REL = 1e-13` (`dd_twin/model/pf_solve_twin.m:80`, verified). §6's *"diff-read against
a git-clean pre-flip record"* is therefore available exactly as written, and it is checked below
rather than assumed.

**§0.2 — the memo's §6 caution against rule N's clause 6 is ITSELF an import, and it does not hold
here.** The memo says *"its clause 6 assumes the staged-attribution rows are invariant, and under a
convention change they are not."* That sentence is §1.-112's reasoning about a **tolerance** change,
where the rows are *defined by* the tolerance mode. **It does not transfer to a convention change**,
because `pf_phase2_probe.m:135` **pins `res_carry = 'none'` on that leg** — which is exactly the
one-line fix §1.-107 PASS 4 made, and P-O1 then measured the rows coming back bit-identical under
this very flip. Clause 6 therefore **imports AS WRITTEN** and is expected to hold; it is `K6` below.
⚠ Its threshold ("bit-identical") was measured at `TOL_REL` = 1e-12, **not** at 1e-13 — see §3.

**§0.3 ⚠⚠⚠ — the memo's §3 caveat 2 quotes a number measured in a DIFFERENT CONFIGURATION FROM THE
ONE BEING SHIPPED.** It reads *"business investment's peak moves 23.3 % (−0.139 → −0.172) and its
peak quarter Q14 → Q16"*. That is `convention_irf_probe_report.txt` §2, and
`probes/convention_irf_probe.m:32` passes `struct('res_carry', CONV{c}, 'res_decay', 1.0)` — **with
no `res_window`, so `res_window = 1`**. The shipping configuration is `res_window = **12**`, where
`res_window_probe_report.txt` §1 measures the carried disequilibrium at **half the size**
(`max|carried|` 2.516e-02 against window 1's 4.967e-02, and T7 −0.00507 against −0.00749).

**So 23.3 % is an indicative magnitude from a NEIGHBOURING configuration, and the IRF move at
`res_window = 12` is UNMEASURED.** This rule therefore predicts the **direction and the mover** and
**declines to predict a size** (P-BB7). This is the §1.-111 pattern — *"check the threshold was
measured in THIS configuration"* — caught **before** the run for the first time in the chain rather
than adjudicated after it.

---

## §1 The change — two lines, one file

```
dd_twin/parity/twin_baseline.m:  res_carry  = 'none';   ->   res_carry  = 'hosts';
dd_twin/parity/twin_baseline.m:  res_window = 1;        ->   res_window = 12;
```

Nothing else. `res_decay` stays 1.0 (rule H's H2 leg, the undecayed carry — the decay legs H4/H5 are
**not** what was ruled). `TOL_REL` is **not** touched. The 1e-10 PF correctness wall is **not**
touched. `'targets'`, `'hosts_real'` and `'all'` remain selectable and unchanged.

**Provenance of each value.** `'hosts'` — rule H, legs H1/H2/H3: `'targets'` is inert (`res_*_O` ≈
9e-16, they are fitted values of their own regressions), `'all'` explodes (+68 %, it carries the
identity and state-law residuals), `'hosts'` is the only mode that isolates the disequilibrium.
`12` — rule K's selection rule, *largest window that passes T7*, fixed before its run; it pays the
one-draw weakness rule H disclosed.

**Every other call site is already correct and this is verified, not assumed.** `pf_phase2_probe.m:135`
pins `'none'` (§1.-107); `trade_drift_probe.m:42/43/52/224`, `eff_regime_probe.m:51/52/69` and
`ygap_carrier_probe.m:36/37/56` — rule N's scope note listed these three as carrying the latent
defect — **all now pin `res_carry='none'` explicitly** (grepped this pass). Every remaining battery
call site (`pf_phase0_probe:87`, `pf_phase2_probe:107`, `pf_monetary_irf` via
`pf_exhibit_setup.m:56`, `monetary_irf:128`, `tot_parking:71/119/490`, `govt_shock:67`,
`cutover_package:48`, `rb3a_probe:67` via an empty `RB3A_BASE`) uses defaults and is a **live** leg,
which is the point.

---

## §2 DEFINITIONS — stated ONCE, precisely; every prediction and clause below REFERS to these

§1.-114(4) recorded the cost of not doing this: P-AA2's prose contradicted its own scored predicate.
Nothing below restates a predicate loosely.

**D-TOKEN(x)** — the last non-blank line of report `x`, compared verbatim.

**D-CLEAN(x)** — `git diff` on report `x` shows changes only on lines containing `run stamp`.

**D-SOLVE(x)** — report `x` is written this run **and** D-TOKEN(x) is not `… ABORTED`.

**D-LEGFAIL — the leg-failure taxonomy.** Every PF leg's outcome is exactly one of four, and each is
recorded **by this name**, never described as a value (§6 of the driver; §1.-112's `t_div` defect):

| name | test |
|---|---|
| **ERRORED** | MATLAB threw; no `d` struct returned; the item's token reads `ABORTED` |
| **DIVERGED** | `d.relres` is **non-finite** (Inf or NaN) |
| **NON-CONVERGED** | `d.ok` **false** at `maxit`, with `d.relres` finite |
| **CONVERGED** | `d.ok` **true** — and only then is `d.relres` compared to the caller's wall |

A leg that is ERRORED / DIVERGED / NON-CONVERGED is **not** a failure of the economics and is never
reported as one; for **K5** it is a failure to solve.

**P-TOKENS** — the eleven battery tokens, in ladder order, at the pre-flip record (`a98d2179`, all
eleven stamped 2026-08-22 21:43–21:45, a single contiguous vintage — checked, not assumed):

| # | item | pre-flip D-TOKEN |
|---|---|---|
| 1 | `pf_phase0_probe` | `PF PHASE-0 PROBE: PASS — the twin solves under perfect foresight` |
| 2 | `pf_phase2_probe` | `PF PHASE-2 PROBE: PASS — the twin has a forward-expectations regime` |
| 3 | `pf_monetary_irf` | `PF PARITY (§6.2 monetary, twin-PF vs ll-R1): WALLS MISS — MEASURED, ATTRIBUTED` |
| 4 | `pf_e2_e3` | `PF E2/E3 (§6.3): ALL WALLS PASS` |
| 5 | `pf_gates_twin` | `PF GATES (twin, §6.5 PF half): WALLS MISS — MEASURED, ATTRIBUTED` |
| 6 | `pilot_gate` | `PILOT GATE: ALL PASS` |
| 7 | `monetary_irf` | `PARITY 1 (monetary, eight legs): WALLS MISS — EXPECTED AT THIS STAGE, ATTRIBUTED ABOVE` |
| 8 | `tot_parking` | `PARITY 2 (permanent ToT parking): WALL FAILURE — T7 LEVEL WALL (§1.-103, fails by design until option B/C)` |
| 9 | `govt_shock` | `PARITY 3 (1pp government spending): WALLS PASS — crowding-out legs miss, attributed` |
| 10 | `cutover_package` | `CUTOVER PACKAGE (§6 items 1, 4, part 5): ALL WALLS PASS` |
| 11 | `rb3a_probe` | `RB3A PROBE: KILL at K2 — option (b) becomes the recorded permanent stance (DECISION_RULE §4)` |

**P-LEGC** — the number in `pf_phase2_report.txt` under *"LEG C HORIZON INSENSITIVITY (production's
gate G3, ported)"*: worst relative difference in the consumption IRF, T = 200 vs 400, over Q1–100.
Pre-flip **1.177e-04**. **Wall 1e-3.**

**P-STAGED** — the five rows of `pf_phase2_report.txt`'s staged-attribution table, produced by the
**pinned trend-OFF leg** at `pf_phase2_probe.m:135` (`struct('trend', false, 'res_carry', 'none')`).
Predicate: **bit-identical to the pre-flip record**.

**P-T7** — `tot_parking_report.txt`, `WALL T7`: mean `AU_Y_GAP` over Q41–200 on the **default**
baseline. Pre-flip **+0.06330**, wall **|·| < 0.01**, reads `false`.

**P-T7D** — the same report's `T7-D` diagnostic mean, computed at `tot_parking.m:609` with
`res_carry='hosts'`, `res_decay=1.0`, `res_window=12` **passed explicitly**. Pre-flip **−0.00507**.

**P-TVALID** — `tot_parking_report.txt`'s ruled fine `T_valid` against `T_ec`. Pre-flip **520 ≥ 346**.

**P-SIGN** — the eight parity-1 sign legs in `monetary_irf_report.txt` (consumption, business inv,
dwelling, prices, employment, unemployment, term structure, exchange rate) plus the `fx_ok` leg.
All read `true` pre-flip.

**P-PFPEAK** — the eight twin-PF peaks in `pf_monetary_irf_report.txt` §*THE EIGHT LEGS*, each a
(magnitude, quarter, sign, `wall`) tuple. Pre-flip: consumption **−0.2428 @Q22**, business inv
**−0.0703 @Q11**, dwelling inv **−0.1234 @Q9**, prices **−0.0304 @Q15**, unemployment **+0.1113
@Q25**, term structure **+0.5149 @Q1**, exchange rate **−0.3084 @Q17**, GDP **−0.1554 @Q20**. All
eight `sign true`, all eight `wall false` (the 5e-2 provisional wall — a stage-1 miss, disclosed).

**P-BWPEAK** — the six backward parity-1 magnitude percentages in `monetary_irf_report.txt`
(*twin as % of certified*). Pre-flip: consumption **84.78 %**, business inv **6.45 %**, dwelling
**31.47 %**, term struct **247.56 %**, exchange rate **23.77 %**, unemployment **79.81 %**.

**P-LEGB** — the **shocked** PF solve that consumes `PESTAR` inside the `pf_exhibit_setup` /
`pf_monetary_irf` path. This is the object §1.-107 killed the flip on. Predicate: **CONVERGED**
(D-LEGFAIL) **and** `d.relres` **< 1e-10**.

---

## §3 PREDICATE PROVENANCE — where each threshold came from, and whether it was measured in THIS configuration

*"THIS configuration"* = `res_carry='hosts'`, `res_window=12`, `res_decay=1.0`, `TOL_REL=1e-13`,
trend-ON, 2T = 400. §1.-111 recorded three instances of a clause firing on its own construction and
§1.-114 a fourth and fifth; this table exists so a sixth is visible in advance.

| predicate | threshold | source | measured in THIS configuration? |
|---|---|---|---|
| **P-LEGC** wall 1e-3 | 1e-3 | production's gate G3, ported §1.-81 | ✅ the **wall** is configuration-free. ⚠ the **value** is not: §1.-107 measured 7.539e-05 under `hosts`/12 at `TOL_REL`=**1e-12**; at 1e-13 it is **UNMEASURED**. **No band is placed on the value.** |
| **P-STAGED** bit-identical | bit-identical | rule N clause 6 | ⚠ measured under this pin at §1.-107 (P-O1 held) at `TOL_REL`=**1e-12**. At 1e-13 **UNMEASURED** — but the pin makes the leg **structurally** convention-independent, so bit-identity is a consequence of the pin, not an empirical band. Checked, not assumed. |
| **P-T7** wall 0.01 | 0.01 | §1.-103, ruled | ✅ configuration-free. Its post-flip **value** −0.00507 was measured in THIS configuration by `res_window_probe` §1 and by `tot_parking`'s own T7-D. |
| **P-TVALID** `T_ec` = 346 | 346 | mining EC 0.034715, §1.-87 ruled criterion | ⚠ `T_ec` is derived from the **mining EC speed**, which the convention does not touch; `T_valid` **is** re-derived on the new baseline path each run. |
| **P-LEGB** wall 1e-10 | 1e-10 | §1.-81 derived relative wall | ✅✅ **measured in THIS configuration** — `pf_legb_probe` leg B, §1.-114: `hosts` / `TOL_REL`=1e-13 / `PESTAR`@400 → **4.417e-16**, `absres/tolf` 1.41e-03. **This single measurement is what licenses the attempt.** |
| **P-PFPEAK / P-BWPEAK** 1e-2 relative | 1e-2 | `pf_monetary_irf` / `monetary_irf` parity walls | ⚠⚠⚠ the **expected mover size** (23.3 %, business inv) was measured at `res_window`=**1**, **NOT** in this configuration — see §0.3. No size is predicted. |
| **P-TOKENS** | verbatim | the committed `a98d2179` reports | ⚠ single vintage 2026-08-22 21:43–21:45, checked. **Re-measured this pass by the reproduction control** (K0). |

---

## §4 THE REPRODUCTION CLAUSE — run the battery UNCHANGED first

§1.-107's standing lesson is that a record must be **reproduced before it may be diffed against**, and
§1.-114 paid for it again. So:

**K0 (reproduction).** Run the full battery in ladder order **with no change at all**, on the clean
tree. It must reproduce **P-TOKENS** (all eleven, verbatim), **P-LEGC** (1.177e-04), **P-T7**
(+0.06330), **P-T7D** (−0.00507) and **P-TVALID** (520). If it does not, **this pass is VOID** — the
pre-flip record is not what the committed reports say and that becomes the finding. A VOID is not a
kill and licenses nothing about the convention.

The reproduction run **is** the pre-flip record everything else is diffed against, so the diff is
attributable to the flip and not to a machine or vintage difference.

---

## §5 THE BATTERY, in ladder order

| # | invocation | items |
|---|---|---|
| 1 | `matlab -batch "run('dd_twin/probes/run_pf_battery.m')"` | `pf_phase0_probe` → `pf_phase2_probe` → `pf_monetary_irf` → `pf_e2_e3` → `pf_gates_twin` |
| 2 | `matlab -batch "run('dd_twin/gates/run_gate_only.m')"` | `pilot_gate` |
| 3 | `matlab -batch "run('dd_twin/parity/run_parity.m')"` | `monetary_irf` → `tot_parking` → `govt_shock` → `cutover_package` |
| 4 | `matlab -batch "run('dd_twin/probes/run_rb3a_probe.m')"` | `rb3a_probe` |

⚠ Parity and the gate **must** be invoked through `run_parity.m` / `run_gate_only.m` — the standing
does-not-compile trap (README). Judged by **report tokens**, never exit codes. A background launch
returns before MATLAB does; every run is confirmed by its report's own **run stamp**, not by a
"completed" notification.

Then: `python3 dd_twin/aux/check_twin_claims.py` and `python3 dd_twin/aux/check_provenance.py`.

---

## §6 KILL CLAUSES — rule N's, **RESTATED** for a convention flip, not imported

**KILL and revert both lines AND every report (`git checkout --`, bit-for-bit — §1.-106's
discipline) if ANY of:**

**K1** a **P-SIGN** leg that reads `true` today reads `false`.

**K2** **P-LEGC** leaves 1e-3. ⚠ Restated deliberately as *the wall only*: P13's clause 6 put a ±5 %
band on LEG C's **value**, which is a **tolerance-change** device. Under a convention change LEG C is
**expected** to move — §1.-107 measured 1.177e-04 → 7.539e-05, a −36 % improvement, which a 5 % band
would have auto-killed. Importing it would be the §1.-111 error for the sixth time.

**K3** **P-TVALID**: `T_valid` falls below `T_ec` = 346.

**K4** the pilot gate stops reading `PILOT GATE: ALL PASS`.

**K5** any battery item fails to solve where it solves today: **D-SOLVE** false, **or** any leg the
reproduction record shows **CONVERGED** returns **ERRORED**, **DIVERGED** or **NON-CONVERGED**
(D-LEGFAIL, each named in the write-up, never described as a value).

**K6** **IMPORTED AS WRITTEN** from rule N clause 6 (see §0.2 — the driver's caution against this
import does not hold, because `:135` pins the leg): **P-STAGED is not bit-identical.**

**K7** any token reading `ALL PASS` / `ALL WALLS PASS` today stops doing so. ⚠ **Scope stated before
the run**: this ranges over **P-TOKENS #4, #6, #10** only. It does **NOT** range over token #8
(`PARITY 2 … WALL FAILURE — T7 LEVEL WALL`), whose change is the **expected consequence** of the
flip and is P-BB3. A clause that killed on the pass it was designed to produce would be firing on its
own construction.

**K8** **RESTATED** — P13's clause 8 cannot import as a kill. Under a convention change the IRFs are
**known to move** (§1.-105, and the residual does **not** cancel: the baseline path itself differs
inside a 346-quarter share transition). So:

* every **P-PFPEAK** / **P-BWPEAK** entry moving more than **1e-2 relative** is a **re-pinning and
  publication obligation** — disclosed with its pre-flip value, post-flip value and quarter. Never a
  free change; never a kill by size alone.
* it **IS a kill** if a peak **changes SIGN**, or `fx_ok` reads `false`, or a leg whose `wall` column
  reads `true` today reads `false`.

**K9** **NEW — the clause the last two attempts died on.** **P-LEGB** must be **CONVERGED** with
`d.relres` **< 1e-10**. `d.ok` / `d.iter` / `d.tolf` / `d.absres` / `d.fp` are printed for it either
way (standing trap). This is the only clause whose threshold was measured in THIS configuration
(§3), and it is the one that licensed the attempt.

**K10** **NEW — scope.** WALL T7's text, its window, its 0.01 wall and `T7-D`'s construction are
**NOT** touched by this pass. The principal ruled *leave T7 alone*. A post-flip T7 that reads `true`
is a **measurement**, not a re-scope.

**A kill is a legitimate exit** and leaves §1.-105..-114's findings intact.

---

## §7 PREDICTIONS — stated before the run, never edited after

* **P-BB1** (K0) the reproduction run returns **P-TOKENS** verbatim, **P-LEGC** 1.177e-04, **P-T7**
  +0.06330, **P-T7D** −0.00507, **P-TVALID** 520.
* **P-BB2** (**the flip took**) post-flip, **P-T7 and P-T7D read the same value to all printed
  digits**, because T7 now takes the default and T7-D passes `hosts`/12 explicitly. If they differ,
  the flip did not take, or `res_window` did not move → **VOID**, not a kill.
* **P-BB3** **P-T7** reads `-0.00507 : true`, and **P-TOKENS #8 changes** — the one token expected to
  change, excluded from K7 by construction (§6).
* **P-BB4** **P-LEGB** is **CONVERGED** with `d.relres` < 1e-10 — §1.-114's 4.417e-16 reproduces
  inside the live battery path, not only inside `pf_legb_probe`.
* **P-BB5** **P-STAGED** bit-identical (K6).
* **P-BB6** **P-LEGC** stays inside 1e-3. **No band on its value** — §3.
* **P-BB7** at least one **P-BWPEAK** entry moves more than 1e-2 relative, and **business investment
  is the largest mover**. ⚠ **No size is predicted** — 23.3 % was measured at `res_window` = 1 and
  this ships 12 (§0.3). Scored on *direction and identity of the mover only*.
* **P-BB8** **P-TVALID** ≥ 346 (K3).
* **P-BB9** every **P-PFPEAK** keeps its **sign**, and `fx_ok` stays `true` in both the backward and
  the PF exhibits (K8's kill half). ⚠ Provenance: `convention_irf_probe` §3 measured `fx_ok` true
  under both conventions — at `res_window` = 1. At 12 it is **UNMEASURED**; predicted, not imported.

A prediction here that turns out wrong is recorded in the **SUCCESSOR** rule, **never edited in this
file**. A prediction that cannot be tested is recorded **UNMEASURED**, never as false.

---

## §8 ⚠ What this pass may NOT do

No clause widens the **1e-10** PF correctness wall. No clause touches `TOL_REL`, `'absolute'` or
`'derived'`. No clause re-scopes **WALL T7** or **T7-D** (K10). No clause moves `res_decay` off 1.0.
**One change at a time**: the two `twin_baseline.m` lines and nothing else — in particular, T7-D
becoming redundant under the flip (it will read the same number as T7) is a **successor** obligation
to re-site it onto the `'none'` counterfactual, **recorded and not done here**, because a probe
edited in the same pass that flips the default cannot be independently checked.

Production is untouched and authoritative until cutover. R6: a PF path certifies EXISTENCE only.
Nothing is committed — the tree is left dirty and reported.

## §9 Hard rules carried in

Judge by report **tokens**, never exit codes. Never `run()` twin scripts by path — call BY NAME with
CWD = `dd_twin/model/`, through the four runners in §5. `dynatol.f` is a **stopping** rule;
`d.relres` is the **correctness** test. Print `d.ok` / `d.iter` / `d.tolf` / `d.absres` / `d.fp` in
every PF diagnostic. A diverged ramp is a **measurement** — guard on non-finite `dP.relres`.
Comparator bands WARN; gate walls BLOCK. Never impose against a significant estimate. Register entry
per session; memory updated; roadmap ledger updated.
