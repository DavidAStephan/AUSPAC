# NEXT SESSION — dd-twin: the `tolrel` re-pinning pass. The Q520 wall is CURED; adopting the cure is the work.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 009b4b95 (dirty — §1.-110/-111 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**How to invoke:** *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_tolrel_repin.md"*. Supersedes
`NEXT_SESSION_dd_twin_pf_horizon_wall.md`, kept as the record of PASS 10's pre-registration.
Standing multi-session driver: `research/sessions_archive/NEXT_SESSION_dd_twin_roadmap.md` (ledger current as of
§1.-111).

**Read first, in order:** register **§1.-111**, §1.-110, §1.-109, §1.-108, §1.-107 (the chain reads
as one argument and each entry corrects the one before it); `dd_twin/README.md` — the newest nine
trap entries are this chain's; `research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/FINDINGS_{P1011,P89,P67}.md`
and `DECISION_RULE_{P8,P9,P10,P11}.md`. Memory:
`project_dd_twin_q520_stopping_rule_2026_08_22` and its neighbours back to
`project_dd_twin_residual_convention_2026_08_22`.

---

## §1 Where things stand — all `[stated]`, controls held in every pass

**The carried-residual convention's PF cost is LOCATED** (§1.-110): one boundary wedge reaching
≈250 quarters back, decaying at the twin's own **(1−ec)·β = 0.9584 ⇒ ec = 0.0221** (the wage host).
Interior Q1–380 **2.976e-11**, terminal band 6.945e-11, **LEG C's own window 4.458e-16** — so
§1.-108's 8× is a **`PESTAR`-VALUE debt**, newly named and unpaid, not residual-field contamination.

**The Q520 blocker is CURED, and it was never the convention** (§1.-111, shipped `res_carry='none'`
throughout):

| `tolrel` | 2T = 400 `relres` | 2T = 520 `relres` | 520 `iter` |
|---|---|---|---|
| 1e-12 (shipped) | 6.621e-16 PASS | **8.622e-07 fail** | 2 |
| **1e-14** | **4.926e-16 PASS** | **6.612e-16 PASS** | 4 |
| 1e-16 | Inf (diverges) | Inf (diverges) | 201 |

**The mechanism**: `dynatol.f = tolrel · max|endo|` is a **single ∞-norm scalar** while correctness
is measured **per equation**; the trend grows `max|endo|` **9.3×** over 120 extra quarters, the
fixed-point re-solve warm-starts from a converged path, and **Newton's second iterate is already
inside the grown wall so it stops**. ⚠ **A better warm start with a loose absolute wall gives a
WORSE answer** — the 520 **seed**, under the same wall, reads 6.595e-16.

**Battery tokens — check before reading any baseline:** `PILOT GATE: ALL PASS` ·
`PARITY 1 … WALLS MISS — EXPECTED AT THIS STAGE` · `PARITY 2 … WALL FAILURE — T7 LEVEL WALL`
(⚠ **expected**; read `T7-D`) · `CUTOVER PACKAGE: ALL WALLS PASS` · `PF PHASE-0 PROBE: PASS` ·
`PF PHASE-2 PROBE: PASS` (a FAIL is a regression — stop) · `PF E2/E3: ALL WALLS PASS` ·
`PF PARITY … WALLS MISS — MEASURED, ATTRIBUTED` · `RB3A PROBE: KILL at K2` · `CHECK T: PASS` ·
`CHECK V: PASS`.

## §2 ⛔ THE LIVE ITEM — the `TOL_REL` re-pinning pass

`pf_solve_twin`'s own header states the requirement: *"If a tightened value is ever adopted it must
apply to EVERY leg, control and shipped alike — a stopping rule tightened for one configuration only
is the tuning this option exists to avoid."* Two horizons and one no-shock baseline **are not the
battery**. The pass to run:

1. **Pre-register first**, with numeric thresholds, and carry the standing clauses this chain has
   each needed: the **reproduction** clause; an explicit **leg-failure** clause; and — new at
   §1.-111 — **state what every predicate RANGES OVER and where its threshold came from, and check
   that threshold was measured in THIS configuration.**
2. **Bracket the value.** 1e-14 works at both horizons; 1e-16 diverges at both. **1e-15 is
   untested** and is the obvious candidate for a safety margin. Locate the floor rather than
   adopting the first value that works.
3. **Run the whole battery at the candidate**, diff-read against the shipped numbers: pilot gate,
   parity 1 / 2, cutover package, PF phase-0 / phase-2 / E2-E3, PF parity, `rb3a_probe`. Rule N's
   kill clauses apply. ⚠ Expect **LEG C and every PF-derived exhibit to move** — the stopping rule
   changes where Newton lands, and §1.-95 measured that a pinned record cannot survive that kind of
   change silently.
4. **Disclose it as a loosening/tightening**, as §1.-95 did: the gating quantity stays `d.relres`
   against the **unchanged** 1e-10 wall, and the controls must be seen failing in the same report.

⚠ **Do NOT widen the 1e-10 correctness wall.** It is a gate wall, not a comparator.

**Then, and only then, the horizon question re-opens**: with 520 solving clean, PASS 9's
`hosts`-at-520 leg becomes runnable and the horizon remedy for the carried-residual wedge is testable
for the first time. ⚠ Its one horizon-comparable number points against it and is `[inferred]`, not a
verdict: the carry's **seed** goes 1.268e-11 @400 (§1.-107) → 9.514e-10 @520 (§1.-110), **75× for
120 quarters**.

## §3 ⛔ The coupled ruling still reserved for the principal — untouched by six passes

Reserved by `DECISION_RULE_H.md` clause 1 **before the answer was known**, honoured through two flip
attempts and PASSES 6–11. One question:

1. **Which convention ships**, if any — `hosts`/12 (T7 −0.00507), `hosts_real`/12 (−0.00611), or
   `none` with the level disclosed.
2. **Whether WALL T7 should be re-scoped** — as written it measures how far the launch data sits
   from the model's own fixed point, a **fit** statistic wearing a stability wall's clothes.
   §1.-106 added `T7-D` (flagless diagnostic) and deliberately did not touch the wall.

Adoption either way is a **re-pinning pass** with rule N's kill clauses, not a default flip.

## §4 DO NOT RE-CHASE — refuted with controls, each with its measurement

| candidate | verdict |
|---|---|
| the Q520 failure as a **terminal-condition form** problem | **REFUTED** — Newton converged (`ok` true, `iter` 2), its ∞-norm test was satisfied (9.574e-06 ≤ 1.018e-05), and `tolrel`=1e-14 cures it entirely. |
| the Q520 failure as **`res_carry`'s** | **REFUTED** — it is under the SHIPPED `'none'` convention. |
| the Q520 failure as the **fixed-point iteration** | **REFUTED** — `d.fp` → exactly 0 at 520, 8.206e-05 at 400. |
| a **per-equation stopping rule** as *required* | not refuted, but **not required for this** — a 100× tighter scalar clears 520 today (§1.-95's debt stands as the robust answer). |
| the fixed point's `relres` as a **TRUNCATION** statistic / as **GLOBAL** | both **REFUTED** (§1.-110 PASS 8) — one wedge, ≈250q reach, floor before ≈Q140. |
| §1.-108's LEG C 8× as **residual-field contamination in LEG C's window** | refuted — that window reads **4.458e-16**; it is a `PESTAR`-VALUE debt. |
| **D3**, the nominal unit root / the **normalisation-artefact** reading | refuted — `hosts_real` is worse (2.204e-10); scale falls 1.91× while \|R\| rises 5.5e4×. |
| **B-b** wage slack / **B-c** rate channels / **B-a** target constants | refuted **on sign** (it amplifies) / needs ×25 / closes 81 % and still fails. |
| `res_carry` = `'targets'` / `'all'` | exactly inert (8.9e-16) / explodes (+68 %, it moves the accounting). |
| **R-B3(a)** reopening on a fixed baseline | refuted — LEG C 1.510e-03 → **1.240e-02**. Option (b) permanent. |
| carrying with **decay** short enough to die before T | probably refuted — §1.-107 measured 0.99 → +0.043 against a 0.01 wall. |

## §5 Outstanding hygiene

**PAID at §1.-110**: `probes/{trade_drift,eff_regime,ygap_carrier}_probe.m` pin `res_carry='none'`
at every `twin_baseline` call site. ⚠ The pin rests on a **proof** of bit-identity, not a re-run
(`twin_baseline` initialises `res_carry='none'` and reads `res_decay`/`res_window` only inside
`if ~strcmp(res_carry,'none')`). **Confirm on their next real re-run.**

## §6 Standing traps (the README ledger is the full set)

Judge by report **tokens**, never exit codes — MATLAB segfaults at teardown, and **a `nohup … &`
launch returns before MATLAB does, so a "completed" notification is not a finished run**: check the
report's own run stamp. Never `run()` twin scripts; call BY NAME with CWD = `dd_twin/model/`.
`dynatol.f` is a **stopping** rule and `d.relres` the **correctness** test. `pval` vs `pval_block`.
Run `check_twin_claims.py` **and** `check_provenance.py` after any block or prose change. **Print
`d.ok`, `d.iter`, `d.tolf`, `d.absres` and `d.fp` in every PF diagnostic — they are free and they
separate the readings** (§1.-111). **A diverged ramp is a MEASUREMENT; guard on non-finite
`dP.relres` and do not spend a fixed point on it** (§1.-111). **A wall passing at 7 % of its budget
is not evidence of health** (§1.-107). **A diagnostic probe must reproduce the failure before it may
explain it** (§1.-107). **Write a new pass as a SUCCESSOR probe with its own report** (§1.-110).
**A pre-registered clause that turns out wrong is recorded in its SUCCESSOR rule, never edited in
place** — and it fired on its own predicate's construction three passes running (§1.-111), which is
exactly what the never-edit discipline made visible.

## §7 Hard rules — unchanged

Production untouched and authoritative until cutover; R6 — a PF path certifies EXISTENCE only;
never commit/push/branch/stash unless asked; one change at a time; rules pre-registered in
`research/<topic>_<date>/` **before** each run and not edited after; every new wall needs a
visibly-failing negative control; comparator bands WARN, gate walls BLOCK; never impose against a
significant estimate — the twin's own included. Register entry per session, memory updated, the
roadmap ledger updated.
