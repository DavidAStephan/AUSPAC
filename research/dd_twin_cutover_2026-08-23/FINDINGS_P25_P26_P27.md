# FINDINGS P25 / P26 / P27 — the wall ruling executed, and a shipped caveat halved

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 2a1429b3 + working tree | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

Rules `DECISION_RULE_P25.md`, `_P26.md`, `_P27.md` — each pre-registered, **none edited after
its run**. Register §1.-120 (P25) and §1.-121 (P26/P27).

---

## §1 VERDICTS

| pass | question | verdict |
|---|---|---|
| **P25** | execute the principal's wall ruling (option C) | **DONE.** Three tiers live; magnitude demoted; **phase NOT demoted** and returned to the principal |
| **P26** | is the thin-neighbourhood caveat still true under the per-equation rule? | ⛔ **VOID by its own K1** — and the reason is the finding |
| **P27** | the same question, with a control that can be satisfied | **ANSWERED: the caveat is HALVED, not retired** |

---

## §2 ⭑⭑ THE ANSWER TO DRIVER §3(5): ONE OF THE TWO NEIGHBOURS IS CURED

`pf_legb_probe`'s two small perturbations of the shipped configuration, re-measured under the
per-equation rule §1.-117 adopted on the ramped path:

| leg | perturbation | §1.-114 (∞-norm rule) | §1.-121 (per-equation) | verdict |
|---|---|---|---|---|
| **C** | `PESTAR` derived at 2T = **520** | `ok=false`, 201 iters, **1.143e-11**, ratio **1.098** | `ok=true`, **4** iters, **4.635e-16**, ratio **0.141** | ⭑ **CURED** |
| **D** | LEG B against its **OWN** fixed point at T = 200 | `ok=false`, 201 iters, **4.322e-11**, ratio **2.483** | **bit-identical, every field** | **UNCHANGED** |

**⭑ AND THE MECHANISM SEPARATES THEM, WHICH IS WHY THEY WERE NEVER PREDICTED TO MOVE TOGETHER.**
The `absres/dynatol.f` ratio is the §1.-111 diagnostic the report already prints. Leg C's old
ratio was **1.098** — *wall-bound*, a stopping-rule failure, and the per-equation rule is exactly
the medicine for that. Leg D's is **2.483** — the residual never got **under** the stopping wall
at all, so it is not a solve stopping early but one **failing to descend** inside `outer_max`.
Different object. **P-B was withheld on precisely this ground and the withholding was right**
(§1.-115: a measurement on one object does not license another).

**So: the shipped configuration works, ONE named neighbour now works, and the per-run
fixed-point route at T = 200 still does not.** The caveat is updated at both generator sites,
not deleted.

---

## §3 ⛔ P26 DIED ON ITS OWN CONTROL, AND THAT IS THE MORE TRANSFERABLE FINDING

P26's **K1** required leg A to reproduce §1.-107's `5.153e-10` at a pinned `tolrel = 1e-12`. It
read **4.417e-16**; `dynatol.f` came back **1000× tighter** (2.582e-08 → 2.582e-11). Cause, and
it is written in the adopted code:

```matlab
pf_solve_pereq.m:74 —  o.tolrel = 1e-15;   % unconditional: a caller's own tolrel
                                           % must not re-loosen the inner wall
```

§1.-117 **deliberately overrides any caller's `tolrel`** — that override is what made the
adoption work (its own third instance of "a device meant to remove a wall's influence
re-creating it elsewhere").

**⚠⚠⚠ A REPRODUCTION CONTROL THAT PINS A TOLERANCE IS RETIRED BY AN ADOPTION THAT OVERRIDES THAT
TOLERANCE.** `pf_legb_probe`'s `VOID` token will now fire **forever** and it *reads like a failed
run while being a consequence of a documented, intended change*. That is the **9th instance** of
the D-FLOOR pattern (a predicate that cannot be satisfied by the thing it names, §1.-116) — and
**P26's K1 imported it, making 10**, in a chain whose standing rule is *"check a quoted threshold
was measured in THIS configuration"*. I checked the convention and the tolerance and did not
check the **solver**.

P26 was **not edited**. P27 replaced the control with one that can be satisfied — leg **D**'s
bit-identity, the leg the adoption did not change — and **disclosed** that the replacement was
chosen after seeing P26's output, which makes it weaker evidence than a control chosen blind.
C2 was written as a *mechanism* test that the data could still fail: **floor AND not wall-bound**.

---

## §4 ⛔ THIRTEEN CONTROL ARMS WENT VACUOUS IN ONE DEFAULT FLIP

Found while preparing P26's run. `pf_legb_probe`'s `NONE` arm read `struct('trend', true)` — it
**inherited** `res_carry`, and §1.-118 made that `'hosts'`. Its `none`-vs-`hosts` comparison had
become `hosts`-vs-`hosts`. **A sweep found thirteen more.** Fourteen control arms, each named for
the convention it was supposed to pin, each silently duplicating the arm it exists to be compared
against — **reporting a difference of zero as a finding.**

⚠ **Latent, not live**: no battery item is affected. `pf_phase2_probe`'s historical leg pins
`res_carry` explicitly (§1.-107's own fix) and `rb3a_probe` deliberately runs the shipped
default. The damage is to any probe **re-run from here** — precisely CLAUDE.md's *"a superseded
tool that still runs is a hazard; one that checks itself against the authoritative artefact is
not"*.

**All fourteen are pinned**, and **Check U gains SECTION 4**: a `twin_baseline` config *labelled*
with a convention must *pin* it. Its control is retrospective — run against `HEAD`, the state the
flip actually left behind, it reports all fourteen.

**⚠⚠ Eighth instance of "PINNING IS NOT A ONE-TIME ACT", and the largest: one default flip
retired thirteen controls at once, and nothing moved, nothing failed, no token changed.**

---

## §5 P25 — WHAT THE RULING ACTUALLY BOUGHT, AND WHAT IT COST

* **Three tiers, live in `monetary_irf.m` and `pf_monetary_irf.m` and nowhere else.** TIER 1
  STRUCTURAL blocks; TIER 2 PHASE blocks (and is **red**, 4 of 4); TIER 3 MAGNITUDE is a
  comparator with the 1e-2 / 5e-2 bands **retained and printed**.
* **⚠⚠ The cost, at both sites and in the register's words: the twin ships with NO BLOCKING TEST
  THAT ITS RESPONSES ARE THE RIGHT SIZE.**
* **⛔ A demoted tier may never make a token greener.** Seven and eight legs stopped being tested;
  the tokens are forbidden a bare pass and name the tier-3 count at every read.
* **Scope held**: `pf_gates_twin`'s `W3e` is a jumper-reversion **correctness** wall, untouched,
  still red. Every out-of-scope report: **0 non-stamp lines**.
* **No measurement moved** — peaks, peak-quarters, relative misses, magnitude table, residuals
  all bit-identical.
* **K5 on both blocking tiers**: tier 1 **seen failing** on a planted `sign_ok = false` run
  through the real battery, reverted byte-identical; tier 2 seen failing on the live tree.

### ⚠⚠⚠ And the correction that had to come first

The memo the ruling was taken on said *"PHASE is exact on both investment legs"*. **It is exact
on neither**, and the sentence came from `monetary_irf.m`'s own summary — **read and carried
forward by me in the pass whose entire finding was that a report's summary contradicts its own
walls.** `git show 6d4a5587` shows it was **false when written**. So phase was **not** demoted:
the premise for including it in the structural set had failed, and demoting it anyway would have
been "widen until green" arriving *inside an executed ruling*.

**KNOWING A CLASS EXISTS DOES NOT PROTECT YOU FROM IT; ONLY A MECHANICAL CHECK DOES.** Hence
**Check U section 3** — a report's prose against its own wall verdicts — which catches all three
historical instances **unaided, on untouched report vintages**, including the §1.-97 fossil that
took five sessions to find by hand. ⭑ **Retrospective controls beat planted ones**: nothing about
those reports was written for the test.
