# STOP REPORT — T16 / STAGE 8a, 2026-09-01

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 04b25960 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->

<!-- battery T16A | endo 330 (aux 65) | exo 115 | param 683 | mod_sha1 ef004854ab30
     ladder stopped under §B of research/sessions_archive/NEW_SESSION_PROMPT.md -->

## §1 WHY THIS IS A STOP

**Two pre-registered clauses fired.** §F requires the stopping rule be honoured, and it is
honoured here even though I can explain both outcomes — an explanation I find persuasive is not
the same as a clause not firing, and the whole point of writing kill clauses in advance is that
they bind when the answer is interesting.

| trigger | what fired |
|---|---|
| **P4 kill** | *"impact response UP ⇒ mis-signed bridge; STOP."* The monetary-shock consumption leg went **−1.299119 → −1.338689 @Q18**, i.e. `\|response\|` **UP 3.0 %**, where the prereg predicted it would weaken. |
| **§B PF clause** | a NEW PF abort: `PF PHASE-2 PROBE: FAIL` (was PASS at T15A). It does **not** resist attribution (§3), but `PF 0 aborts` is in §B's *"Preserve at every commit"* list and is not preserved. |

⛔ **STOPPING IS NOT REVERTING.** §B directs *"write `STOP_REPORT.md`, commit, end"*. The T16 port
is committed **with all of its evidence**, so the principal has a clean, reversible decision. On
everything except the two clauses above the landing is strong: **PILOT GATE ALL PASS**, 12/12
blocks PORTED, all three BGP walls PASS, **0 sign flips**, **0 verdict transitions**, `AU_PV_YH`
SS **exactly 0**, dims exact, five controls passing and two of them demonstrated to fail.

---

## §2 THE PREDICTIONS, SCORED HONESTLY

| # | prediction | outcome |
|---|---|---|
| P1 | `AU_PV_YH` endogenous in the joint model, not varexo | ✅ **PASS** — `consumption_joint.mod:158` (`var`), equation `:1808`; C-T16c(2) asserts it against Check F's F3 leak |
| P2 | SS = 0 to 1e-12 | ✅ **PASS — MEASURED, not argued**: `0.000000e+00` exactly, and all twelve read states exactly 0. ⭐ This is *why* the `pi_m` leg was refused: its deviation form would have injected a constant −2.95e-06 into an equation with no residual to absorb it. |
| P3 | 10–60 of 136 legs move | ⚠ **MISSED — 115 of 136 moved.** 0 sign flips, 0 verdict transitions (both verified leg-by-leg). **My band was wrong, not the result**: this re-weights *every* income leg of the largest demand block and adds a lag, so a small move on nearly every leg is the expected shape. A band should have been set on leg *magnitude*, not leg *count*. |
| P4 | monetary consumption response weakens | ❌ **KILL FIRED — see §4.** −1.299119 → −1.338689 @Q18. |
| P5 | three walls stay PASS | ✅ **PASS** — 0.0004 / 0.0072 / 0.0066 against 0.013 / 0.022 / 0.020. The economy leg **improved** (0.0005 → 0.0004). |
| P6 | Check F's F2 `c` INERT % rises | ⚠ **MISSED — it held at 0.45 %.** My reasoning conflated *a new reader of a frozen state* with *a larger frozen share of the belief h-vector*. F2 measures the latter; the h-vectors are untouched by a target-equation change, so F2 correctly did not move. |
| P7 | endo +1, aux +0..1 | ✅ **PASS, at the better end** — `endo 329 → 330`, **`aux 65 → 65`**, `exo 115` unchanged, `param 686 → 683` (**−3**, the retired collapsed weights). No aux was created because `AU_G_GAP(-1)` is **already read 16 times** in the joint model, so `AUX_EXO_LAG_949_0` pre-existed. |

**Controls.** C-T16a (a_c_yh = a_c_pv = 1) pass · **C-T16b FIRED FOR REAL** during the block check
and was right (§5) · C-T16c(1)/(2) pass · C-T16d pass · **C-T16e demonstrated to fail** on a
deliberate 12th-decimal perturbation, then reverted.

---

## §3 THE PF PHASE-2 ABORT — FULLY ATTRIBUTED, AND THE PROBE'S OWN DIAGNOSIS IS WRONG

The probe reports:

> ⛔ the control DID NOT FIRE — the trend-off derivation no longer fails.
> **The spiral healed silently (a model change?).** Attribute before trusting any trend-ON
> re-record; this probe FAILS until it is understood.

**The spiral did not heal.** `pf_termpe` classifies a host by
`min(|gObs−gR|, |gObs−gN|) < 0.45·|gN−gR|`, with `gR = 0`, `gN = 6.25e-03` ⇒ boundary
**2.8125e-03**. On the trend-OFF path, `AU_PQ`:

| | gObs | ratio to boundary | verdict |
|---|---|---|---|
| frozen record (pre-T16) | 2.8205e-03 | **1.0028** | refused — by 0.28 % |
| T16A | 2.7981e-03 | **0.9949** | `REAL` — by 0.51 % |

The arithmetic is confirmed by the probe's own printed `distance 0.995`. **The drift moved 0.79 %
and the threshold sits inside that move.** `AU_PQ`'s trend-off drift is still sitting almost
exactly midway between the real and nominal BGP rates — which *is* the pathology the control was
built to catch. What changed is which side of a knife-edge a **binary** verdict landed on.

⇒ **The control is not wrong to fire; its *verdict* is simply not robust at this margin, and its
printed diagnosis ("healed") is not supported by its own numbers.**

⛔ **NOT SILENCED, NOT RE-PINNED, NOT RE-FREZEN.** This control guards a principal ruling
(§1.-225(3), the trend-ON terminal-PE authorization). Re-adjudicating it is **not an agent's
call** — that is the fence, named as §A's lesson requires. Checks **U and W are left FAILING** for
the same reason: re-freezing the parity record from a battery that carries a PF abort would
launder exactly what this report exists to disclose.

---

## §4 WHY P4 CAME OUT THE OTHER WAY — AND WHY ITS STATED DIAGNOSIS IS REFUTED

P4's kill clause named a diagnosis: *"impact response UP ⇒ **mis-signed bridge**"*. **That
diagnosis is refuted by four independent controls**, so the clause fired on a real effect with the
wrong cause attached:

1. **C-T16b** re-derives all thirteen coefficients — **signs included** — from the compiled belief
   VAR at every build, max |d| = 4.90e-13.
2. **C-T16e** asserts the `.mod`'s literal terms *and their bridge form* against the history build,
   and was demonstrated to fail on a 12th-decimal change.
3. **0 sign flips** across all 136 legs; `WALL P1 sign of the consumption peak matches the
   certified ll answer : true`.
4. `AU_PV_YH` SS is exactly 0 and the BGP walls improved — a mis-signed bridge does neither.

**The mechanism, and my prereg reasoning was simply too shallow.** I argued only from the legs the
collapse *over*-weighted (`b_yhat_nm` +46 %) and concluded the channel must weaken. But the same
measurement showed the collapse **under**-weighted `b_u_gap` by 37 %, and `b_u_gap`'s coefficient
is **negative** (−0.0334). Under a tightening `u_gap` rises, so restoring that weight pushes the
income PV **further down**. The port also adds eleven states the collapse could not see, including
`b_yhat_dw_gap` at **6.6 %** of PV mass with a positive coefficient — and dwelling investment falls
under a tightening, again deepening the response.

⇒ **A fuller income PV transmits monetary policy more completely, not less.** That is very
plausibly the *right* answer, and it is the opposite of what I predicted. **It is the principal's
call whether a 3.0 % deeper monetary consumption trough is an improvement in fidelity or a
regression** — which is precisely why the clause was written, and why it is not mine to wave
through.

---

## §5 THE BEST THING THAT HAPPENED, AND IT COST TWO MINUTES

**C-T16b fired on its author, in the block check, before any battery was spent.** The control
re-derives production's literal from the compiled belief VAR; my first version left `pi_m`'s row
out of the companion on the reasoning *"`pi_m` is a REFUSED leg, so its row cannot matter."* That
confuses a state's role as a **regressor** of `pv_yh` with its role as a **law** in the companion:
`b_s_gap` and `b_s_gap_lag` are both **written** legs whose only route into `pv_yh` is `var_pi_m`'s
ERPT term. The assert reported `|d| = 2.46e-04` on `b_s_gap_lag` and named the leg.

⭐ §B's *"BLOCK-CHECK BEFORE YOU SPEND A BATTERY"* is worth its own line in the next driver: this
session it caught a defect at two minutes that would have cost twenty, for the **fifth** time.

---

## §6 WHAT THE PRINCIPAL IS BEING ASKED

1. **Keep or revert T16.** The port is committed and self-contained. Kept, it replaces a
   measurably wrong 7-state collapse (`b_yhat_nm` +46 %, `b_i_gap`/`b_pi_au_gap` +41 %, `b_u_gap`
   −37 %, eleven states invisible = 13.8 % of PV mass) with production's own literal at 4.9e-13,
   and pays G24's precondition. Reverted, the monetary consumption trough returns to −1.299.
2. **The PF phase-2 negative control** (§3). Its binary verdict is not robust at a 0.3 % margin and
   its printed diagnosis is unsupported. It guards §1.-225(3) and needs a ruling, not a re-pin.
3. **Checks U and W are deliberately left FAILING** and must be re-pinned/re-frozen by whoever
   accepts item 1 — from ONE battery set, with `--register=` (traps 54/55).
