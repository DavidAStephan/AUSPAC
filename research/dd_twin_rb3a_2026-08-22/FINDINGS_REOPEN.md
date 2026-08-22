# FINDINGS (R-B3(a) REOPEN) — §1.-108: the kill STANDS and its recorded CAUSE is REFUTED. The convention costs the PF solve 4–5 orders of accuracy, at the terminal-condition fixed point

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 26cb1bc4 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register **§1.-108**. Rule `DECISION_RULE_REOPEN.md`, pre-registered, not edited after the run.
Probe `dd_twin/probes/rb3a_probe.m` (parameterisation default-inert). Production untouched;
`res_carry` default `'none'`; nothing shipped.

## The test, and it was set before either number was known

§1.-103 fixed the success criterion in advance: *"T7 passes on the shipped baseline **AND**
`run_rb3a_probe` re-run reads LEG C < 1e-3 — if paying D1 does not lift it, **the attribution was
wrong and that is a finding**."* T7 passing under the convention is measured (−0.00507). This pass
ran the other half.

## The control held, and it matters that it was run

CTRL (default baseline) reproduced §1.-101 **line for line** — LEG C 1.510e-03, token
`KILL at K2` — which also proves that everything added since (the `pf_phase2_probe` pin,
`opt.tolrel`, three `twin_baseline` options, this probe's own parameterisation) is genuinely
default-inert. *A gate report is not proof the gate ran*, and this is what running it bought.

## P-Q2 is REFUTED, and decisively

| | CTRL (`none`) | CONV (`hosts`/12) |
|---|---|---|
| **K6 LEG C** | 1.510e-03 | **1.240e-02** |
| LEG C profile Q10 → Q100 | 1.40e-05 → 3.41e-04 | 1.19e-04 → **2.81e-03** |
| same read, 10y IRF | 1.834e-04 | 1.737e-03 |
| same read, `s_gap` | 3.668e-04 | 3.461e-03 |

**Removing the drifting policy gap made LEG C eight times WORSE**, with the whole profile scaled up
in step. So **the §1.-101 kill stands on its own**, option (b) stays permanent, and the **D1/D3
attribution recorded with it is wrong**. Corrected at the generator, dated, not deleted.

## What is actually going on — and a second, independent confirmation of §1.-107

The same run measures the mechanism, and it is the one §1.-107 named:

| leg | CTRL | CONV | factor |
|---|---|---|---|
| K3 seed solve (ramped, no `termPE`) | 6.978e-16 | 6.590e-16 | **1×** |
| **K4 terminal-condition fixed point** | 9.692e-16 | **8.913e-12** | **10⁴** |
| K5 LEG B (consumes `PESTAR`) | 7.114e-16 | 6.033e-11 | 10⁵ |
| K6 LEG C (consumes `PESTAR`) | 1.510e-03 | 1.240e-02 | 8× |

**The seed is untouched; the degradation enters at the terminal-condition fixed point and
propagates through `PESTAR` to every leg that consumes it.** §1.-107 reached the same conclusion
from `pf_phase2_probe` on a different model variant (fixed point 6.621e-16 → 6.945e-11). **Two
independent probes, same object.**

⚠ **And the economics is invariant.** The E3 anticipation ladder — the thing R-B3(a) exists to
deliver, and the thing option (b) cannot do at all — moves in the **third decimal**:

| k | 1 | 4 | 8 | 12 | 16 |
|---|---|---|---|---|---|
| 10y impact, CTRL | +0.4020 | +0.3769 | +0.3482 | +0.3207 | +0.2915 |
| 10y impact, CONV | +0.4032 | +0.3781 | +0.3490 | +0.3211 | +0.2913 |

**P-Q4 holds.** That invariance is the evidence that the degradation is **numerical, not
structural** — the model is answering the same economics and the solver is answering it less
precisely.

## ⚠ P-Q3 was badly worded, and I am recording that rather than reading past it

P-Q3 said *"CONV keeps K0–K5 green"*. **K2 is `false` in the CONTROL too** — it has been the
report's named killing rung since §1.-101 (`KILL at K2`), and my prediction was written as if K0–K5
were all green to begin with. So P-Q3 fires on a defect in the prediction, not on anything the
convention did. Its substantive content — **K3, K4, K5 stay `true`** — holds. Rule clause 3 is
therefore **not** operative (its conclusion, "the extension is not feasible under the convention",
is contradicted by K3/K4/K5 green and the ladder intact); **clause 2 is the operative one.**
That is the **fourth** incomplete clause list this session and it is recorded, not repaired.

## What this changes

1. **R-B3(a) does not reopen.** Option (b) stays the permanent stance — now on a measured reason.
2. **§1.-101's D1/D3 attribution is struck.** The drifting gap was real, was the convention, and was
   not what killed LEG C.
3. **§1.-107's PASS 6 target is confirmed by a second probe**: the terminal-condition fixed point,
   not LEG B and not LEG C. Both are downstream of `PESTAR`.
4. **The convention's cost is now characterised**: ~10⁴–10⁵ of PF solution accuracy, entering at one
   named place, with the economics invariant to three decimals. That is a far more tractable object
   than "the convention breaks PF".

## The method note

The pre-registered criterion came from a session that had every reason to want it to pass — §1.-103
wrote it while recommending the pay it was meant to validate — and it is what makes today's negative
result usable instead of embarrassing. **A criterion is only worth what it was worth before you knew
the answer.**
