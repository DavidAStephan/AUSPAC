# FINDINGS — stage 3, session 5: the `n_nm` population-growth port is **KILLED AT K7 AND REVERTED**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-99. Rule pre-registered in `DECISION_RULE.md` (this folder) before any change and
not edited after. The whole attempt is archived in `killed_attempt/` (five sources + three
reports). Production untouched; R6 holds; nothing committed by the delegate.

**Session verdict: the port reaches K6 green — including a new identity wall at exact machine
zero and the strongest WALL 6 row in the block — and dies at K7, on a mechanism the ladder
localises exactly. The pre-registered stationarity kill clause did NOT fire, and it should
have: that is the most useful thing this session produced.**

---

## §1 — The precondition, and it found a live loading that reached the twin through nothing

`au_pac.mod:2199`, `n_hat`. Of six gap loadings: `a_n_i` = `a_n_pi` = `a_n_u` = **0** (dead, as
in `ih`); `a_n_y` = 0.257 **already ported** at §1.-75; `a_n_rw` = −0.0159 deferred (§4);
and **`a_n_pop` = 1 on `dln_pop_bar` — the LARGEST coefficient in the target — recorded as not
ported because *"the bridge carries no population trend"*.**

⚠ **That reason went false at §1.-96**, which built `AU_POP_L` for the `ih` scarcity port. The
same enabling event, one block over — and nothing had revisited the sentence. (⚠ Check T did not
catch this one: the claim names no `AU_*` variable, which is its stated blind spot, met in
practice on the very next block.)

⚠⚠ **The block's header was stale in two further places and contradicted its own code**: it
opened *"the twin CANNOT CONSTRUCT [the gap] … no supply block"* and concluded *"SIMPLE kind-dd
target"*, while the same file has declared a `pac_target_info` composite since §1.-75. Corrected
with the attempt and **kept corrected after the revert**, since it was never about the port.

## §2 — What was built, and K0–K6 were green

`AU_DPOP` = `diff(AU_POP_L)`: a bridge series, a REALIZED IDENTITY in `supply.mod`
(`AU_DPOP = diff(AU_POP_L) + res_AU_DPOP`), a PERCEIVED AR(1) in `employment.mod` (not
cherrypicked — the established convention), a **kind ll** component at `a_n_pop_w` = 1 with
**NO unit bridge** (both sides log class — the `a_ih_hd` shape, the opposite of `a_pQ_u_w`'s
two bridges), and a new **WALL 13**.

| rung | result |
|---|---|
| **K0** WALL 13 | `max\|res_AU_DPOP\|` = **0.000e+00**, exact machine zero; negative control fires at **3e+09×** the wall |
| **K1** compile / aggregate | pass |
| **K2** mint | pass |
| **K3** host NLS | non-degenerate, but see §3 — `au_ecm_pac_n` **0.0717 → 0.0305** |
| **K4** WALL 6 | the new component is **the most strongly loaded ll component in the block** — ratio **3.793** against `AU_Y_GAP`'s 2.357 |
| **K5** pilot gate | `PILOT GATE: ALL PASS` |
| **K6** `tot_parking` | `ALL WALLS PASS`, `T_shk` = 346, T2/T3 evaluated; `cutover_package ALL WALLS PASS` |
| **K7** PF battery | ⛔ **FAIL** — see §3 |

⚠ **K0 failed on its FIRST run and the wall is why the port got no further undetected**:
`res_AU_DPOP` was ABSENT from the inverted residuals because `supply.m`'s cherrypick list had
not been extended. **Omitting a realized law from that list does not fail loudly** — it surfaces
only as a missing residual in the identity wall that guards it. That is the §1.-96 template's
"a new state owes a new identity wall" earning its keep on its fourth instance, and the lesson
is now in `supply.m` beside the list.

## §3 — ⛔ K7 KILLS IT, and the mechanism is measured, not inferred

`pf_phase2_probe` **aborts** on its own correctness assertion:

> the terminal-condition fixed point: absolute 1.216e-06 (ok = true), **CORRECTNESS relres =
> 1.262e-07 (wall 1e-10) : false**

The PESTAR fixed point stops on its stopping rule while nine orders above the correctness wall,
so LEG C is never reached and `PF PHASE-2` never returns PASS.

**It is the port, and the before/after is exact.** Pre-port the same leg read absolute
**1.164e-10** and relres **4.629e-16**; after the revert it reads **6.621e-16**. Four orders on
the absolute residual, nine on the correctness residual, restored exactly by reverting.

⚠ **It is NOT the §1.-95 named debt.** That debt is the stopping rule normalising by `max|endo|`
while `relres` normalises per equation, leaving ~12 % margin on the tightest §6.3 solve — a
marginal story. This is not marginal, and the mechanism is arithmetic:

> `PESTAR = ec·g/(1−(1−ec)β)`, and the fixed-point iteration is a contraction of modulus
> **(1−ec)β**. The port halved the employment host's EC speed, so the modulus went
> **0.9097 → 0.9501**, and the iteration no longer reaches the wall in its allotted steps.

And the EC halving is itself the port's doing: a **near-unit-root** component in the target makes
the target track something close to a random walk, and NLS answers by slowing the error
correction. The chain is: persistent component ⇒ slower `ec` ⇒ slower PESTAR contraction ⇒ the
terminal condition is no longer solved to the correctness standard.

**Per the pre-registered rule the first failure kills and reverts.** Reverted; the whole pipeline
re-run on the reverted sources reproduces the §1.-98 battery **content-identically**, verified by
diff and not by token: `PILOT GATE: ALL PASS`, `tot_parking ALL WALLS PASS`,
`cutover_package ALL WALLS PASS`, `PF PHASE-2: PASS`, LEG C **1.177e-04**, §6.3 `ALL WALLS PASS`.

### ⚠⚠⚠ The pre-registered stationarity kill clause did NOT fire, and it should have

§5 of the rule said: *"`au_n_dpop_ar_L1` at or above **0.99** kills"*, on the ground that a
kind-ll component must be stationary and population growth is highly persistent. Measured:
**0.9863492754** — **inside the clause by 0.0037**, so it passed, and the ladder killed the port
two rungs later for a consequence of exactly the persistence the clause was written to catch.

**The clause was right about the risk and wrong about the number**, and the number was a guess
dressed as a threshold. ⚠ **It is NOT restated here to make it fire retrospectively** — that
would be editing a rule after seeing its outcome, which is the one thing the pre-registration
discipline exists to prevent. It is recorded as a NAMED question with the evidence attached:
**what perceived persistence can a kind-ll component carry before it degrades the PESTAR
contraction?** The answer is now bracketed by measurement — 0.9775 (`AU_I_GAP`, shipped and
fine) works, 0.9863 does not — and that bracket is worth more than the threshold would have been.

## §4 — What the attempt measured on the way, and it is kept

`a_n_rw` = −0.0159 was deferred, and its inherited *"an effective 1.6e-4 — immaterial"* is a
RAW-COEFFICIENT argument of exactly the class §1.-98 withdrew for `a_pQ_u`. The attempt's block
report computed the bound in WALL 6's own units; that code went with the revert, and the bound is
re-derivable from `killed_attempt/employment_block_report.txt`. ⚠ Its **second** stated reason
survives either way and is separate: the twin's real wage is **entangled with employment itself**
(`AU_W`'s host reads `diff(log(AU_YER/AU_N))`), so declaring it closes a loop that
constructibility does not touch.

## §5 — Predictions

* **P-N1 CONFIRMED, at the very top of its range**: `au_n_dpop_ar_L1` = 0.9863 in (0.5, 0.99).
* **P-N2 mostly held**: parity 1's employment leg moved −0.131999 → −0.138825 % (+5.2 %) on the
  monetary shock. The rule predicted "almost nothing" because `dln_pop_bar` is exogenous to a
  policy innovation; the move is second-hand, through the slowed EC rather than the component's
  own state. **Stating that expectation in advance is what §1.-96 asked for**, and it is why no
  time was spent reading the monetary IRF as evidence about this channel.
* **P-N3 NEVER TESTED**: the population-shock probe was to run after the ladder. The port died
  first, so the probe was never written. Recorded as untested rather than assumed.
* **⚠ P-N4 REFUTED on its second half**: the rule predicted the new row would land **below**
  `AU_Y_GAP`'s. It landed **above** — 3.793 against 2.357 — making it the block's most strongly
  loaded ll component. The prediction reasoned from population growth's small standard deviation
  and ignored that a near-unit-root state mints a very large `h`. **That is the same error P-D
  made at §1.-97 in the opposite direction**, and it is the third time this session that the
  persistence term, not the weight, decided a WALL 6 row.

## §6 — ⛔ FOR THE PRINCIPAL, presented and NOT taken

**`a_n_pop` = 1 is a live production loading, the largest in `n_hat`, and it is now a MEASURED
debt rather than an unavailable one.** The options, none taken:

* **A (recommended)** — leave it as a disclosed debt and move to trade. The port is not blocked
  by anything about population; it is blocked by the PESTAR fixed point's tolerance for a
  slow-error-correcting host, which is a HARNESS question and touches every block.
* **B** — re-scope the PESTAR fixed point (more iterations, or a per-equation stopping rule —
  the §1.-95 named debt) and re-try the port on top. ⛔ A wall redesign, and the principal's.
* **C** — damp `au_n_dpop_ar_L1` to fit the kind-ll slot. **NOT recommended and close to
  prohibited**: it is imposing a stylised fact against a significant estimate, and the rule
  pre-committed against it.
* **D** — declare `AU_DPOP` as part of the dd component instead of a kind-ll one. Untested, and
  it changes what the growth-neutrality term means; a Design question, not a re-try.
