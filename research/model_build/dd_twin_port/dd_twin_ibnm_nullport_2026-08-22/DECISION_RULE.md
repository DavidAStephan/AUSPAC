# DECISION RULE — stage 3, session 3a: `ib_nm`, the NULL-PORT verification

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (clean at writing) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**PRE-REGISTERED before any change.** Stage 3's rollout under R-B2 (§1.-89), continuing
§1.-95 (consumption) and §1.-96 (`ih`). Production untouched; R6 holds.

The stage-3 prompt scoped `ib_nm` at §1.-96 as a **likely NULL PORT** and marked the scoping
`[inferred]`, with the instruction: **verify it, do not assume it.** This rule states what
would REFUTE the null-port reading before the evidence is gathered.

---

## §1 — The precondition, READ FROM THE COMPILED MODEL

`au_pac.mod:2147`:

```
ib_hat = rho_ib_aux*ib_hat(-1)
       + (1-rho_ib_aux)*(ln_QN_nm_cyc(-1) - sigma_nm*rKB_hat(-1)) + eps_var_ib
```

`rho_ib_aux` = 0.694, `sigma_nm` = 0.5366 (both `model_facts.py`, compiled). **Exactly two
drivers, and no third term of any kind.** Contrast `c_hat` (`:2140`, eleven terms) and
`ih_hat` (`:2192`, eight).

| live driver | twin counterpart | status |
|---|---|---|
| `ln_QN_nm_cyc(-1)` — capital-inclusive non-market potential | `AU_IB_NM_O` on `AU_ELS_L(-1)` at `au_binv_scale` = 1, **kind dd** component | present; driver SUBSTITUTED (§1.-77, disclosed in-block) |
| `sigma_nm*rKB_hat(-1)` — the business user cost | `AU_RKB_GAP`, **kind ll** component at `sigma_nm_w` = −0.005366 = −`sigma_nm`/100 | present; driver SUBSTITUTED (real 10y gap vs a real WACC), disclosed |

**So the target's component SET is complete and the null-port reading survives the read.**

## §2 — What would REFUTE it (stated before the evidence)

The null port is refuted if ANY of these holds:

1. **R1** — the live target carries a third driver the twin's target does not (read `:2147`).
2. **R2** — a declared twin component is not actually reachable by a policy innovation, i.e.
   `AU_RKB_GAP` is still the residual-driven AR(1) it was before §1.-74. The tracked
   `parity/monetary_irf_report.txt` **asserts exactly this in prose** ("`AU_RKB_GAP`, whose law
   in the twin is driven by its own residual alone. THERE IS STILL NO TERM STRUCTURE IN THE
   TWIN"), so the claim must be settled by measurement, not by reading either artefact.
3. **R3** — the component is declared but weightless (WALL 6 ratio below 1e-3).

## §3 — THE MEASUREMENT (new probe, no model change)

`probes/rkb_channel_probe.m`, the `hd_channel_probe` template applied to the shock this
channel IS about — the 100bp policy innovation, which for the rate channel is the RIGHT
instrument (the §1.-96 lesson does not transfer: scarcity needed a population shock because
it is a slow negative feedback; a user-cost channel is what a monetary shock is for).

* **LEG 1** — the shipped model: the monetary response of `AU_IB_NM`, and the chain
  `AU_I_GAP → AU_I10Y_GAP → AU_RKB_GAP → AU_IB_NM_TARGET`.
* **LEG 2** — the component's own counterfactual, `sigma_nm_w = 0`, one parameter, the same
  model. This is the only honest control for "what does the component carry" (§1.-96).
* **LEG 3** — the ACCELERATOR counterfactual, `au_binv_ygap = 0`, so the response is
  decomposed into its two named channels rather than attributed by argument.

**No walls are added to the battery and no parameter changes.** The probe is evidence.

## §4 — PREDICTIONS, stated before the run

* **P-A**: the rate channel is LIVE — LEG 1 minus LEG 2 is nonzero and NEGATIVE at the
  business-investment peak (a tightening raises the user cost and cuts investment).
  ⚠ If it is zero, R2 fires, the null port is REFUTED, and `ib_nm` becomes a real port.
* **P-B**: the rate channel is nevertheless a MINORITY of the twin's already-small response,
  because `au_rkb_i10y` = 0.6811 × `au_i10y_i0` = 0.5149 delivers only ~0.35 %/q of user-cost
  gap per 1 %/q of policy gap, and it is then weighted by `sigma_nm_w` = −0.005366.
  **Direction and share only — no magnitude target, which would be tuning.**
* **P-C**: the 0.9355 relative miss on parity 1's business-investment leg is therefore a
  channel-STRENGTH result (the §1.-79 D2 weak-rate-channels debt), not a target-CONTENT gap.

## §5 — THE STALE-PROSE FINDING, and what is done about it

`parity/monetary_irf.m`'s attribution section carries two claims that the compiled twin
refutes, written before §1.-74/§1.-77 and never revisited:

* "THERE IS STILL NO TERM STRUCTURE IN THE TWIN" — `blocks/financial.mod:104` gives
  `AU_RKB_GAP` a realized law on `AU_I10Y_GAP` at an estimated `au_rkb_i10y` = 0.6811, and the
  same report's own WALL P13/P14 read the twin's 10y response;
* "non-mining investment's O-target is built on observed GDP" — §1.-77 moved it to
  `AU_ELS_L`, and `AU_YER` is not even a declared exogenous of the block any more.

**The prose is corrected in the generator** (`parity/monetary_irf.m`), against the measurement,
with the superseded reading kept and dated rather than deleted. Nothing numerical moves — the
report's walls, numbers and token are untouched, which is checked by diff.

## §6 — THE FORK, and it is recorded either way

Per the prompt: **(a)** write `ib_nm` up as a null port and move to `pQ_nm`; **(b)** bring the
ruled R-B3(a) probe forward, which ⛔ re-orders the ruled sequence and is memo-and-STOP.
**This session takes (a)** — the recommended branch — provided §2's R1–R3 all fail to fire.
If any fires, the session stops on `ib_nm` and ports it instead.

## §7 — Kill clauses

A probe adds no walls, so the only kill is a harness one: if `rkb_channel_probe` cannot be made
to run without touching a shipped parameter permanently, it is abandoned and the null port is
adjudicated on the code read alone, labelled `[stated]` for the wiring and `[unmeasured]` for
the magnitude. Every parameter override is restored in the same script (`pval` + reset), which
is asserted at the end of the probe.
