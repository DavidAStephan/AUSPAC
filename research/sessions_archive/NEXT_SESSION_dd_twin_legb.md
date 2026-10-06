# NEXT SESSION — dd-twin: LEG B. The one PF question left, and the two things that have changed under it.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 009b4b95 (dirty — §1.-110..113 uncommitted, TOL_REL flip included) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**How to invoke:** *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_legb.md"*. Supersedes
`NEXT_SESSION_dd_twin_tolrel_repin.md`, kept as the record of PASS 12/13's pre-registration.
Standing driver: `research/sessions_archive/NEXT_SESSION_dd_twin_roadmap.md` (ledger current as of §1.-113).

**Read first, in order:** register **§1.-113**, §1.-112, §1.-111, §1.-110, §1.-107 (the chain reads
as one argument); `dd_twin/README.md` — the newest thirteen trap entries are this chain's;
`research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/FINDINGS_{P14,P1213,P1011,P89,P67}.md` and
`DECISION_RULE_{P8..P14}.md`. Memory: `project_dd_twin_tolrel_repin_horizon_2026_08_22` and
neighbours back to `project_dd_twin_residual_convention_2026_08_22`.

⚠ **The working tree carries an uncommitted DEFAULT CHANGE**: `dd_twin/model/pf_solve_twin.m`,
`TOL_REL = 1e-12 → 1e-13` (§1.-112), together with the battery reports regenerated under it. If the
principal has not committed it, `git status` will show them; **do not re-run the battery expecting
the old numbers**.

---

## §1 Where things stand — all `[stated]`

**The PF harness.** `TOL_REL` = **1e-13**, battery-clean on every restated kill clause: eleven
tokens unchanged, LEG C **1.177e-04 bit-identical**, all eight twin-PF IRF peaks bit-identical, the
backward half **0 non-stamp lines** across five reports. It pays §1.-95's own named §6.3 margin debt
(SR/E2 **8.78e-11 / 9.08e-11 → 4.40e-16 / 5.18e-16**). **Usable window [1e-12, 1e-14].** ⚠ One
disclosed cost: the **T = 60 rung** of the report-only horizon ladder no longer converges.

**The convention's PF cost.** One boundary wedge in the wage–price block, decaying backward at the
twin's own **(1−ec)·β = 0.9584**, **anchored to T and translating with it**:

| | 2T = 400 | 2T = 520 |
|---|---|---|
| `q(T)` (the wedge at the boundary) | 6.945e-11 | **7.255e-11** (invariant) |
| fixed **Q1–400** window | 6.945e-11 | **4.360e-13** |
| crossover `XC1` | Q143 | **Q254** |
| LEG C window Q1–100 | 4.308e-16 | 4.422e-16 |

**So the longer-horizon remedy WORKS**, and how much longer is measured, not assumed.

**Battery tokens — check before reading any baseline:** `PILOT GATE: ALL PASS` ·
`PARITY 1 … WALLS MISS — EXPECTED AT THIS STAGE` · `PARITY 2 … WALL FAILURE — T7 LEVEL WALL`
(⚠ **expected**; read `T7-D`) · `PARITY 3 … WALLS PASS` · `CUTOVER PACKAGE: ALL WALLS PASS` ·
`PF PHASE-0 PROBE: PASS` · `PF PHASE-2 PROBE: PASS` · `PF E2/E3: ALL WALLS PASS` ·
`PF PARITY … WALLS MISS — MEASURED, ATTRIBUTED` · `PF GATES … WALLS MISS — MEASURED, ATTRIBUTED` ·
`RB3A PROBE: KILL at K2` · `CHECK T: PASS` · `CHECK V: PASS`.

## §2 ⛔ THE LIVE ITEM — LEG B, and it is the ONLY PF question left open

**§1.-107's kill was LEG B, not the fixed point.** LEG B is the **shocked** solve that consumes the
fixed point's `PESTAR`; under the carried-residual convention it read **5.153e-10 against the 1e-10
wall** while the no-shock fixed point read 6.945e-11 and **passed**. That is where "a wall passing at
7 % of its budget is not evidence of health" came from.

**Two things have changed under it since, and neither has been tested on LEG B:**

1. **`TOL_REL` = 1e-13.** The same class of failure — Newton stopping inside a loose ∞-norm wall —
   was measured curing itself at 520 by exactly this change (§1.-111/-112). LEG B's 5.153e-10 may be
   the same thing: check `d.ok`, `d.iter`, `d.tolf`, `d.absres` **first**, they are free and no pass
   before §1.-111 printed them.
2. **2T = 520 is now reachable** under the convention (its seed goes 9.514e-10 → **1.572e-15**), and
   the wedge's reach is now measured, so the horizon remedy can be applied to LEG B's own window.

**Pre-register before running**, with numeric thresholds and the standing clauses this chain has
each needed: the **reproduction** clause (LEG B must read 5.153e-10 under the *old* tolerance before
anything is concluded — ⚠ that means an explicit `opt.tolrel = 1e-12` override, since the default
has moved); an explicit **leg-failure** clause distinguishing ERRORED from diverged from
non-converged; and **predicate provenance** — state what each predicate ranges over and where its
threshold came from, and check the threshold was measured in **this** configuration (§1.-111, four
instances).

⚠ **Scope boundary.** Re-running LEG B *diagnostically* changes no default and is fair game.
**Running the convention's full battery is ADOPTION territory** and needs the ⛔ ruling in §3 first.

## §3 ⛔ The coupled ruling still reserved for the principal — untouched by NINE passes

Reserved by `DECISION_RULE_H.md` clause 1 before the answer was known. One question:

1. **Which convention ships**, if any — `hosts`/12 (WALL T7 −0.00507), `hosts_real`/12 (−0.00611),
   or `none` with the level disclosed (+0.06330).
2. **Whether WALL T7 should be re-scoped** — as written it measures how far the launch data sits
   from the model's own fixed point, a **fit** statistic wearing a stability wall's clothes.
   §1.-106 added `T7-D` (flagless diagnostic, both numbers, both kills) and deliberately did not
   touch the wall.

**What the nine passes changed about this ruling:** the PF objection to `hosts` is now *located*
(one boundary wedge), *quantified* (Q1–400 window 4.360e-13 at 2T = 520), and *not* attributable to
D3, to a normalisation artefact, to a truncation statistic, or to the terminal condition's form.
What remains against it is **LEG B**, which is §2.

## §4 DO NOT RE-CHASE — refuted with controls, each with its measurement

| candidate | verdict |
|---|---|
| the Q520 failure as a terminal-condition **form** problem / as `res_carry`'s / as the **fixed-point iteration** | all **REFUTED** (§1.-111): Newton converged (`iter` 2), its ∞-norm test was satisfied, `d.fp` → exactly 0, and it was under the **shipped** convention. |
| a **per-equation** stopping rule as *required* | not refuted, but **not required** — `TOL_REL` = 1e-13 clears it (§1.-112). |
| the §1.-110 wedge as a **stopping-rule artefact** | **REFUTED** (§1.-113 P-Z0b): `hosts` @400 reproduces 6.945e-11 **exactly** at the new tolerance. |
| the wedge **accumulating** with horizon | **REFUTED** (§1.-113): `q(T)` 6.945e-11 → 7.255e-11, invariant. |
| the fixed point's `relres` as **TRUNCATION** / as **GLOBAL** | both **REFUTED** (§1.-110). |
| §1.-108's LEG C 8× as residual-field contamination in LEG C's window | refuted — that window is at the floor; it is a **`PESTAR`-VALUE** debt. |
| **D3** / the **normalisation-artefact** reading | refuted — `hosts_real` is worse; scale falls 1.91× while \|R\| rises 5.5e4×. |
| **B-b** wage slack / **B-c** rate channels / **B-a** target constants | refuted **on sign** / needs ×25 / closes 81 % and still fails. |
| `res_carry` = `'targets'` / `'all'` | exactly inert / explodes (+68 %, moves the accounting). |
| **R-B3(a)** reopening | refuted — LEG C 1.510e-03 → 1.240e-02. Option (b) permanent. |
| carrying with **decay** short enough to die before T | probably refuted — 0.99 → +0.043 against a 0.01 wall. |

## §5 Outstanding hygiene and named debts

* **PAID §1.-110**: `probes/{trade_drift,eff_regime,ygap_carrier}_probe.m` pin `res_carry='none'`.
  ⚠ Rests on a **proof** of bit-identity, not a re-run — confirm on their next real re-run.
* **NEW §1.-112**, `[unexplained]`: the achievable relative floor is **worse at T = 60 than at
  T = 400**. Nothing measured says why a *shorter* horizon should be harder.
* **NEW §1.-110**, unpaid: §1.-108's LEG C degradation is a **`PESTAR`-VALUE** debt, not a
  residual-field one.
* **OPEN §1.-113**: 2T = 520 is the ruled coarse `T_valid`, a **demand-share** criterion. Using it
  as a production horizon needs that validity re-examined — a separate debt from PF solvability.

## §6 Standing traps (the README ledger is the full set)

Judge by report **tokens**, never exit codes — MATLAB segfaults at teardown, and **a `nohup … &`
launch returns before MATLAB does**, so a "completed" notification is not a finished run: check the
report's run stamp. Never `run()` twin scripts; call BY NAME with CWD = `dd_twin/model/`.
`dynatol.f` is a **stopping** rule and `d.relres` the **correctness** test. `pval` vs `pval_block`.
Run `check_twin_claims.py` **and** `check_provenance.py` after any block or prose change. **Print
`d.ok`, `d.iter`, `d.tolf`, `d.absres`, `d.fp` in every PF diagnostic — free, and they separate the
readings** (§1.-111). **A diverged ramp is a MEASUREMENT; guard on non-finite `dP.relres`**
(§1.-111). **Write a new pass as a SUCCESSOR probe with its own report** (§1.-110). **Never import a
clause list from another KIND of change** — rule N's clause 6 auto-kills any tolerance change
(§1.-112). **A pre-registered clause that turns out wrong is recorded in its SUCCESSOR, never edited
in place** — and it fired on its own predicate's construction **four** passes running (§1.-111,
§1.-112). **A prediction that cannot be tested yet is worth writing down — record it `UNMEASURED`,
never as false** (§1.-113: three such held five passes later, one within 3.8 %).

## §7 Hard rules — unchanged

Production untouched and authoritative until cutover; R6 — a PF path certifies EXISTENCE only;
never commit/push/branch/stash unless asked; one change at a time; rules pre-registered in
`research/<topic>_<date>/` **before** each run and not edited after; every new wall needs a
visibly-failing negative control; comparator bands WARN, gate walls BLOCK; never impose against a
significant estimate. Register entry per session, memory updated, roadmap ledger updated.
