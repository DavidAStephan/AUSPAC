# FINDINGS P10 + P11 — the Q520 PF wall is a STOPPING-RULE VALUE, and it is curable

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 009b4b95 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Rules `DECISION_RULE_P10.md` and `DECISION_RULE_P11.md`, both pre-registered before their runs and
**neither edited after**. Probes `dd_twin/probes/pf_wall520_probe.m` and `pf_tolsweep_probe.m` —
successors, so PASSES 6–9's probes and reports are untouched. **Shipped convention (`res_carry =
'none'`) throughout**; `TOL_REL` untouched; the 1e-10 correctness wall untouched; nothing shipped.

---

## PASS 10 — five fields nobody had printed, and they separate three readings in one run

`d.ok`, `d.iter`, `d.tolf`, `d.absres` and `d.fp` had **never been reported by any pass in this
chain**. They are free, and they settle it:

| leg (2T, `tolrel`) | `ok` | `iter` | `dynatol.f` | `absres` | `relres` | worst |
|---|---|---|---|---|---|---|
| 400, 1e-12 | true | 4 | 1.090e-06 | **1.164e-10** | 6.621e-16 | `AU_HH_TARGET` @400 |
| 520, 1e-12 | true | **2** | 1.018e-05 | **9.574e-06** | 8.622e-07 | `PE_MCE_AU_W` @520 |

* **P-V1** Newton **converged** at 520 — `ok` true, **2 iterations**. Not a stall.
* **P-V2** the ∞-norm test **was satisfied**: 9.574e-06 ≤ 1.018e-05 — **94 % of budget**.
* **P-V6** the fixed-point iteration **converged at both horizons** (`d.fp` → 8.206e-05 at 400,
  **exactly 0** at 520). Not the terminal-condition iteration.
* **P-V3** the scale disparity: `max|endo| / S(worst)` = 9.171e5 at 520, and `PERMITTED`
  (= `dynatol.f / S`) 9.171e-07 against `ACHIEVED` 8.622e-07 — **the wall bound the iteration**.
* **P-V5** at 400 the same knob does nothing: `absres` sits **4 orders inside** its wall
  (1.164e-10 vs 1.090e-06) and `relres` is 8 orders inside what the rule permits.

**⚠ The single most diagnostic number is in PASS 10's own seed table and nearly went unread: the
SEED at 520 reads `relres` 6.595e-16.** Same horizon, same wall, same convention — clean. Only the
fixed-point re-solve, which imposes `termPE` and warm-starts from the converged path, lands at
8.622e-07 after **two** Newton steps. `[inferred]` at PASS 10, and **PASS 11 confirms it**: a good
initial guess puts Newton's early iterate inside a loose ∞-norm wall, so it **stops before quadratic
descent reaches the floor**. A better warm start with a loose absolute wall gives a *worse* answer.

### ⚠ Two corrections to PASS 10's own narrative text — neither is a correction to its numbers

1. Its §5 says "a ratio of 9.171e+05, against §1.-95's ~87 at 2T = 400". **The like-for-like number
   is in its own §2: 1.354e5 at 400.** §1.-95's ~87 was measured on a different equation at a
   different rung. The ratio is large at **both** horizons and grows only **6.8×**; what changes is
   **whether the wall binds** — `dynatol.f` scales with `max|endo|`, which the trend grows
   **9.3×** (1.090e+06 → 1.018e+07) over the extra 120 quarters.
2. Its verdict, `THE PER-EQUATION STOPPING-RULE DEBT (§1.-95), NOW BINDING`, rests on P-V4 — that
   tightening `tolrel` to **2.66e-13** buys only 4.84×. That value was quoted from §1.-94's
   **failing rung** as "the measured reachable floor", and PASS 10's own 400 leg reaches
   **1.07e-16 of `max|endo|`** — six orders below it, because the §1.-94 scale-hygiene pass is
   exactly what changed it. **A clause threshold quoted from another pass's configuration inherits
   that configuration's staleness.** PASS 11 tests it.

**The verdict stands as recorded; PASS 10's rule is not edited.**

---

## PASS 11 — ⭑ `tolrel = 1e-14` cures it, at BOTH horizons

| leg | `ok` | `iter` | `dynatol.f` | `absres` | `relres` | vs 1e-10 |
|---|---|---|---|---|---|---|
| 400 @1e-12 | true | 4 | 1.090e-06 | 1.164e-10 | 6.621e-16 | PASS |
| **400 @1e-14** | true | 4 | 1.090e-08 | 2.328e-10 | **4.926e-16** | **PASS** |
| 400 @1e-16 | false | 201 | 1.101e-12 | Inf | Inf | fail |
| 520 @1e-12 | true | **2** | 1.018e-05 | 9.574e-06 | 8.622e-07 | fail |
| **520 @1e-14** | true | **4** | 1.019e-07 | 1.863e-09 | **6.612e-16** | **PASS** |
| 520 @1e-16 | false | 201 | 1.101e-12 | Inf | Inf | fail |

* **P-W0** reproduction exact at both horizons.
* **P-W1 ⭑ held.** At 520, 1e-14 forces `iter` 2 → **4** and takes `relres` **8.622e-07 →
  6.612e-16** — **eleven orders**, and the worst equation moves off `PE_MCE_AU_W` @Q520 entirely
  (now `AU_HH_TARGET` @Q401). **The Q520 spike is gone.**
* **P-W2 failed, and that is the bound it was for**: 1e-16 diverges — at **both** horizons, at a
  rung where `max|endo|` ≈ 1.1e4 (`dynatol.f` 1.101e-12). It is below the harness's reachable floor.
* **P-W4 failed**: `absres` at 400 is **not** invariant (1.164e-10 → 2.328e-10) while `relres`
  *improves* (6.621e-16 → 4.926e-16) — the worst equation changed. Recorded; the prediction was wrong.

### ⚠ The recorded verdict is clause 3, `NOT ADOPTABLE`, and its own table contradicts its text

Clause 3 reads *"the knob fixes 520 and breaks 400"*. **No tested value does that.** 1e-14 fixes
**both**; 1e-16 breaks **both**. The clause fired because **P-W3 was quantified over "EVERY tested
`tolrel`"** — including 1e-16, which the same rule's P-W2 had explicitly anticipated as a
**floor probe**. **A control predicate must range over the CANDIDATE values, not over the values
probed to locate the floor.** What the data says is clause 1, with the smallest working value
**1e-14**. **The rule is not edited and the verdict is not restated**; this is its successor's record.

---

## What is now settled

1. **The Q520 wall is a stopping-rule VALUE, and it is curable.** `tolrel` 1e-12 → 1e-14 takes the
   fixed point from 8.622e-07 to **6.612e-16** at 2T = 520 while leaving 2T = 400 at the floor.
   **Not** a terminal-condition form problem, **not** the residual convention, **not** an
   architectural requirement for a per-equation stopping rule.
2. **The mechanism is warm-start × loose ∞-norm wall.** `dynatol.f = tolrel · max|endo|` grows with
   the horizon (9.3× over 120 quarters); the fixed-point re-solve warm-starts from a converged path;
   Newton's second iterate is already inside the grown wall and it stops — leaving a residual that
   the equation's own small scale turns into 8.622e-07. `[stated]`: the seed, which is not warm-started
   the same way, reads 6.595e-16 at the same horizon under the same wall.
3. **The usable range is bounded above and below.** 1e-16 diverges at both horizons; 1e-12 fails at
   520. Between 1e-14 and 1e-16 is **untested**.
4. **§1.-95's per-equation stopping rule is not refuted — it is not REQUIRED for this.** A
   per-equation rule would still be the robust answer; a 100× tighter scalar clears 520 today.

## ⛔ What is NOT settled, and is not this pass's to settle

**Adoption.** Changing `TOL_REL` moves the stopping rule of **every** PF solve in the twin, and
`pf_solve_twin`'s own header requires a tightened value to apply to every leg, control and shipped
alike. That is a **re-pinning pass** with rule N's kill clauses, its own pre-registration, a
visibly-failing negative control, and the shipped numbers re-published. Two horizons and one
baseline are not the battery. **And the ⛔ coupled convention / WALL-T7 ruling remains the
principal's** — nothing in PASSES 10–11 touches it, since both ran the shipped convention.

## ⚠⚠ The method finding, and it is now a pattern of THREE

Three consecutive passes had a pre-registered clause fire on **its own predicate's construction**
rather than on the phenomenon:

| pass | clause fired | the defect in the predicate |
|---|---|---|
| **P8** | 4, `GLOBAL` | contiguity drawn at the control's **maximum** — one floor-level quarter breaks it |
| **P10** | 2, `debt NOW BINDING` | tightening value **quoted from a superseded configuration** (2.66e-13) |
| **P11** | 3, `NOT ADOPTABLE` | control **quantified over floor-probe values**, not candidate values |

In every case the *measurement* was right, the *numbers* reproduce, and the successor caught it
because the correction was written as a **falsifiable prediction** rather than as an edit. **The
discipline is what made the pattern visible**: had any of the three rules been edited to fire the
"right" clause, there would be no pattern to see. The standing lesson for every future clause list:
**state what the predicate ranges over and where its threshold came from, and check that the
threshold was measured in THIS configuration.**
