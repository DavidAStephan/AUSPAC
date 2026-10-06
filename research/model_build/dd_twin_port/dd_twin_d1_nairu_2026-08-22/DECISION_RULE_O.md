# DECISION RULE O — PASS 5 (diagnostic): is LEG B's failure a STOPPING RULE or the SOLUTION?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: e44b54e3 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-107. Successor to `DECISION_RULE_N.md`, whose clause 7 fired. Probe
`dd_twin/probes/pf_legb_tol_probe.m`. **Report-only; the default stays `'none'`.** This pass
**diagnoses and does not re-flip** — a third flip attempt is not licensed by a diagnostic.

## What PASS 4 established

The pin **worked**: `pf_phase2_probe.m:128` pinned to `res_carry = 'none'`, the historical leg
solved, and its **staged-attribution rows came out bit-identical** to the pre-flip record (P-O1's
second half). Under the flip: `WALL T7 −0.00507 (PASS)`, `PARITY 2: ALL WALLS PASS`,
`CUTOVER: ALL WALLS PASS`, `PILOT GATE: ALL PASS`, `PF PHASE-0: PASS`, `PF E2/E3: ALL WALLS PASS`,
every parity-1 sign wall intact, and **PF LEG C improved, 1.177e-04 → 7.539e-05**.

It was killed by **clause 7** on one leg: **LEG B**, PF solution accuracy —
`relres = 5.153e-10` against the `1e-10` correctness wall, in 4 iterations, with the **absolute**
residual passing comfortably (3.607e-09 against a derived 2.582e-08).

## The question, and why it is not rhetorical

`pf_solve_twin` under `tolmode 'relative'` sets `options_.dynatol.f = TOL_REL * max|endo|` with
`TOL_REL = 1e-12`, and §1.-95's doctrine is explicit: **`dynatol.f` is a STOPPING rule, `d.relres`
is the CORRECTNESS test.** So LEG B failing means the Newton *stopped* before correctness was
reached — which a tighter stopping rule may fix, and tightening a stopping rule is the **opposite**
of widening a wall.

⚠ **But the gap is 10⁶, not a margin.** The shipped baseline reaches `5.252e-16`; the convention
reaches `5.153e-10`. That is not the look of a solve stopped one iteration early, and the honest
alternative is that the carried residuals make the stacked system **worse conditioned**, in which
case no stopping rule reaches 1e-10 and the convention is genuinely blocked here. **Which of those
it is, is the whole content of this pass.**

## The change and the legs

`pf_solve_twin` gains `opt.tolrel` (default **1e-12**, so it is bit-identical when unused). LEG B's
own call — `pf_solve_ramp(T = 200, a, struct('tolmode','relative','auxinit',true))` — is run under
`res_carry = 'hosts'/12` at `tolrel` ∈ {1e-12, 1e-13, 1e-14, 1e-15}, with the shipped `'none'`
baseline at 1e-12 as the **control**.

## Predictions

* **P-P1** the `'none'` control reads `relres ≈ 5.25e-16` — the device reproduces LEG B. Otherwise VOID.
* **P-P2** `'hosts'` at `tolrel = 1e-12` reproduces `5.153e-10 ± 20 %`.
* **P-P3** `relres` falls **monotonically** as `tolrel` tightens.
* **P-P4** some `tolrel ≥ 1e-15` brings `'hosts'` **below 1e-10**.

## The rule

1. **P-P4 holds** → LEG B's failure is a **STOPPING RULE**, not the solution. PASS 6 is licensed:
   re-flip with the tightened stopping rule, full battery, rule N's kill clauses unchanged. ⚠ The
   tightened `tolrel` must then apply to **every** leg, control and shipped alike, and the shipped
   `'none'` numbers must be re-published — a stopping rule changed for one configuration only would
   be exactly the tuning this pass exists to avoid.
2. **P-P4 fails** → the carried residuals leave the stacked system unable to reach the correctness
   wall. **The convention is blocked on PF accuracy**, that is a real property and not a harness
   artefact, and the ship question goes to the principal with it: the level exhibits can pass
   `res_carry = 'hosts'` explicitly while the shipped default stays `'none'`.
3. **P-P3 fails (non-monotone)** → the measurement is not reading what it claims; report and stop.
4. **P-P1 fails** → VOID.

## Hard rules carried in

Production untouched. Default stays `'none'`. **No re-flip in this pass**, whatever the outcome.
Judged by the report token.
