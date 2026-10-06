> **⛔ SUPERSEDED 2026-08-23 — DO NOT USE AS A DRIVER.** The ruling this memo reserved was
> **given (course (a)), killed at §1.-115, and DELIVERED at §1.-118**: `res_carry='hosts'`/12 is
> live, `WALL T7` −0.00507, `PARITY 2: ALL WALLS PASS`, T7 never touched. ⚠ Two numbers in here
> are stale: §3's *"business investment's peak moves 23.3 %"* was measured at `res_window` = **1**,
> not the shipped **12** (measured **14.88 %** — rule P16 §0.3), and §3's *"`TOL_REL` = 1e-13 is
> uncommitted"* was already paid. Current driver:
> **`research/sessions_archive/NEXT_SESSION_dd_twin_cutover.md`**. Kept for the reasoning, not the state.

# ⛔ DECISION MEMO — the residual-convention ruling. The PF blocker chain is measured out; the ruling is the only thing left.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 009b4b95 (dirty — §1.-110..114 uncommitted, TOL_REL flip included) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**How to invoke:** *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_convention_ruling.md"*.
Supersedes `NEXT_SESSION_dd_twin_legb.md`. Standing driver:
`research/sessions_archive/NEXT_SESSION_dd_twin_roadmap.md` (ledger current as of §1.-114).

⚠ **This is a decision memo, not an implementation driver.** `DECISION_RULE_H.md` clause 1 reserved
this ruling **before the answer was known**, and ten passes (§1.-105 … §1.-114) have honoured it.
What has changed is that the reservation is **no longer waiting on a diagnosis**.

**Read first:** register **§1.-114**, §1.-113, §1.-112, §1.-111, §1.-110, then §1.-107 and §1.-105;
`dd_twin/README.md` (the newest ~18 trap entries are this chain's);
`research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/FINDINGS_{P15,P14,P1213,P1011,P89,P67,G,F,E}.md`.

⚠ **The working tree carries an uncommitted DEFAULT CHANGE**: `pf_solve_twin.m`,
`TOL_REL = 1e-12 → 1e-13` (§1.-112), plus the battery reports regenerated under it.

---

## §1 The question, unchanged since §1.-105

`parity/twin_baseline.m` zeroes every `res_*` from Q1, which teleports each PAC block to its fitted
target — at launch **mining's target sits at 2.04× actual mining investment** — so the no-shock
projection is the model sprinting to its own internal fixed point. That sprint is the whole of the
"+6 % baseline boom".

1. **Which convention ships**, if any?
2. **Should WALL T7 be re-scoped?** As written it measures *how far the launch data sits from the
   model's own fixed point* — a **fit** statistic wearing a stability wall's clothes. §1.-106 added
   `T7-D` (a flagless diagnostic carrying both numbers and both kills) and deliberately did **not**
   touch the wall, because re-scoping a wall until it goes green is what the hard rules forbid.

## §2 The three options, with their measured numbers

| | mean `AU_Y_GAP` Q41–200 (**WALL T7**, wall \|·\| < 0.01) | `U_GAP` | `I_GAP` |
|---|---|---|---|
| **`none`** — shipped | **+0.06330** ❌ | −5.17 pp | +3.83 %/q |
| **`hosts`/12** | **−0.00507** ✅ | +0.38 pp | −0.07 %/q |
| **`hosts_real`/12** | **−0.00611** ✅ | — | — |

**The level result is carry-invariant** — it does not depend on which host set is carried.

## §3 What the ten passes settled — every line `[stated]`, each with its own control

**The PF case against `hosts` is measured out.**

| objection | status |
|---|---|
| §1.-107's **LEG B** kill (5.153e-10) — *the actual kill* | **VOID on the current harness**: reproduced to four digits, then **4.417e-16** under §1.-112's re-pin (§1.-114) |
| the no-shock **fixed point** | **passes** (6.945e-11 < 1e-10) — and always did; §1.-107's warning was that passing at 7 % of budget is not health |
| §1.-108's **LEG C** 8× | its own window is at the floor (4.458e-16) — a **`PESTAR`-value** debt, newly named (§1.-110) |
| the **residual-field wedge** | one boundary wedge in the wage–price block, decaying at the twin's own (1−ec)·β = 0.9584, **horizon-invariant**, Q1–400 window **4.360e-13** at 2T = 520 (§1.-110, §1.-113) |
| **D3**, the nominal unit root | refuted — `hosts_real` is *worse* (2.204e-10, 39 periods over the wall vs 0) |
| the **normalisation-artefact** reading | refuted — scale falls 1.91× while \|R\| rises 5.5e4× |
| **truncation** / **global** readings | both refuted by the horizon split (§1.-110) |

**⚠ Three things that must travel with that.**

1. **The passing point is not robust.** Legs C and D of §1.-114 are small perturbations of the
   passing configuration — a `PESTAR` derived 120 quarters further out, or derived at T = 200 —
   and **neither converges** (`ok` false at `maxit`, `absres/tolf` 1.098 and 2.483). The shipped
   configuration works; the neighbourhood is thin.
2. **Adoption is a RE-PINNING pass, never a default flip** (§1.-105, measured): the convention is
   **not** inert for the shock exhibits — **business investment's peak moves 23.3 %** (−0.139 →
   −0.172) and its peak quarter Q14 → Q16 against `monetary_irf`'s 1e-2 relative walls, because
   mining carries the largest launch residual inside a 346-quarter share transition.
3. **`TOL_REL` = 1e-13 is uncommitted.** Every PF number above depends on it.

## §4 The three courses, and what each costs

**(a) Ship `hosts`/12.** WALL T7 passes for the first time, with nothing estimated, imposed, ported
or tuned. Costs: a full re-pinning pass (rule N's kill clauses, ⚠ **restated for its kind, never
imported** — §1.-112), the business-investment IRF re-published, and the thin-neighbourhood caveat
disclosed. The PF objections are measured out but the convention has never faced the **full battery**.

**(b) Ship `hosts_real`/12.** T7 −0.00611, essentially the same level. ⚠ It is **worse** on PF
(2.204e-10, 39 equation-periods over the wall against 0) and §1.-109 named it for what it is: **a
workaround for an unpaid debt (D3), not a payment of one**. Little to recommend it over (a).

**(c) Keep `none` and disclose the level.** Zero implementation risk; `T7-D` already carries both
numbers and both kills. Costs: the twin's headline projection keeps a **+6 % output gap** that is
**known to be an artefact of the projection convention**, and every level exhibit inherits it.

## §5 ⚠ My recommendation — labelled as mine, and my record in this chain is mixed

**(a), `hosts`/12, as a pre-registered re-pinning pass.** It is the only option that removes a known
artefact rather than documenting it, the level result is carry-invariant, and every PF objection
raised against it over ten passes has been measured and answered rather than argued away.

⚠ **Weigh that against my track record here.** In this same chain I recommended the wage Phillips
slack leg as the brake on the boom and it **amplified** it — refuted *on sign*, by my own null
control (§1.-105). I predicted the PF degradation was a normalisation artefact (refuted), that it
was D3 (refuted), that LEG B would not yield to the tolerance (refuted), and that the imposed
`PESTAR` was the cost (refuted — removing it makes things worse). **The measurements have held; my
mechanistic priors have not.** Treat §5 as the weakest paragraph in this memo.

## §6 If the ruling is (a) or (b) — the pass that follows

Pre-register it **before** touching a default, with the standing clauses this chain has each needed:
the **reproduction** clause; an explicit **leg-failure** clause (ERRORED vs diverged vs
non-converged, each named, never described as a value); **predicate provenance** — state what each
predicate ranges over and where its threshold came from, and **check the threshold was measured in
THIS configuration** (§1.-111/-114, five instances, one of them in a prediction); and **define each
predicate once, precisely, and refer to it** rather than restating it loosely (§1.-114).
⚠ **Rule N's clause list must be RESTATED for a convention flip, not imported** — its clause 6
assumes the staged-attribution rows are invariant, and under a convention change they are not.

Then: flip `res_carry`, run the **full** battery in ladder order, diff-read against a git-clean
pre-flip record, and either adopt with the business-investment re-pin published, or **revert
bit-for-bit** (§1.-106's discipline: every battery report restored).

## §7 Standing traps and hard rules

See `dd_twin/README.md` — the full ledger. The load-bearing ones for this pass: judge by report
**tokens**, never exit codes; **a `nohup … &` launch returns before MATLAB does**, so a "completed"
notification is not a finished run; never `run()` twin scripts, call BY NAME with CWD =
`dd_twin/model/`; `dynatol.f` is a **stopping** rule and `d.relres` the **correctness** test; print
`d.ok`/`d.iter`/`d.tolf`/`d.absres`/`d.fp` in every PF diagnostic; a **diverged ramp is a
measurement** — guard on non-finite `dP.relres`; write each pass as a **successor probe with its own
report**; **a pre-registered clause that turns out wrong is recorded in its SUCCESSOR, never edited
in place**; **a prediction that cannot be tested yet is recorded `UNMEASURED`, never as false**.

Hard rules unchanged: production untouched and authoritative until cutover; R6 — a PF path certifies
EXISTENCE only; never commit/push/branch/stash unless asked; one change at a time; comparator bands
WARN, gate walls BLOCK; never impose against a significant estimate. Register entry per session,
memory updated, roadmap ledger updated.
