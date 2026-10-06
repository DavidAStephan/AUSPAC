# DECISION RULE P43 — K2 fired, and its own premise was wrong: an identity wall must be derived from the SOLVER

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: e74c964f62c3 | repo-head: 2a1429b3 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**PRE-REGISTERED BEFORE ANY EDIT OR RUN.** Successor to `DECISION_RULE_P42`, which is **not
edited**. Fourth consecutive rule whose predecessor's defect is recorded here rather than patched
there — and the first in this pass where the defect is in a **kill clause** rather than in an
instrument.

---

## §0 ⛔ WHAT HAPPENED, AND WHY P42's K2 CANNOT BE OBEYED AS WRITTEN

P42's run **stopped at its own assert**, exactly as designed:

```
phase_attribution: node AU_PI_GAP does NOT reproduce its own left-hand side
(max rel resid 1.911e-08 over the horizon). THE NODE TABLE IS WRONG — rule P42 K2.
```

⭑ **THE ASSERT DID ITS JOB.** No result from that run was reported as a model fact, which is the
whole reason it is an `assert` and not an observation (§1.-131). **That part of P42 is vindicated.**

**K2 then says:** *"The node table is wrong. Fix it, re-run, and record that the first transcription
was wrong — do not adjust the tolerance."* ⚠⚠ **K2 ASSERTS ITS OWN DIAGNOSIS.** It offers exactly
one explanation for a fired assert and forbids the alternative, and **before writing this rule I
went and measured which it actually was** (`pigap_node_diag.m`, run first, evidence
`pigap_node_diag.txt`):

| shock | max abs error | rel to the LHS | rel to the TERMS |
|---|---|---|---|
| `eps_c` | 1.0372e-08 | 3.119e-07 | 2.735e-07 |
| `eps_s` | 4.4909e-08 | 2.127e-07 | 1.735e-07 |
| `eps_pibar_au` | 4.7786e-09 | 1.911e-08 | 1.911e-08 |
| `eps_ustar` **A** | **8.7174e-08** | 1.274e-06 | 1.274e-06 |
| `eps_ustar` **B** | **8.7174e-08** | 1.274e-06 | 1.274e-06 |
| `eps_pop_bar` **B** | **8.7174e-08** | 1.323e-06 | 1.323e-06 |
| `eps_wdr` | 8.0919e-09 | 3.903e-07 | 3.024e-07 |

**TWO THINGS FALL OUT, AND THE SECOND WAS NOT PREDICTED.**

1. ⛔ **THE CANCELLATION HYPOTHESIS IS REFUTED.** "rel to TERMS" is `1e-7`–`1e-6`, nowhere near
   double precision. So the error is **not** a large-terms-nearly-cancelling artefact of my
   residual *scale*, which was the obvious alternative and the one I expected to find.
2. ⭑⭑⭑ **THREE DIFFERENT SHOCKS RETURN AN *IDENTICAL* `8.7174e-08`.** Three arms with different
   instruments and magnitudes cannot share an error to five significant figures unless the error
   comes from something they **share** — and the only thing they share is the **baseline
   simulation `s0`**, which is differenced out of every leg. **The error is the SOLVER's, not the
   transcription's.**

**THE MECHANISM, and it is one this project already has a name for.** `twin_baseline` pins
`options_.dynatol.f = 1e-9`, an **ABSOLUTE** residual tolerance on the stacked Newton (§1.-73). Each
simulation therefore satisfies every equation only to ~1e-9. `AU_PI_GAP = 100*diff(log(AU_PQ)) -
AU_PIBAR` carries a **×100 unit bridge**, so a 1e-9 residual in the price block arrives in
`AU_PI_GAP` at ~1e-7. **That is the observed order exactly.**

⚠⚠ **SO K2's PREMISE IS FALSE HERE, AND OBEYING K2 LITERALLY WOULD MEAN "FIXING" A NODE THAT IS
CORRECT.** Per non-negotiable 6 the clause is **not edited in P42**; it is superseded here, with its
reason. **The transferable lesson:** *a kill clause that names its own diagnosis is a hypothesis
wearing a rule's clothes. Kill on the SYMPTOM; diagnose afterwards.* K2 should have read
*"stop and diagnose"*, not *"the node table is wrong"*.

## §1 THE FIX — §1.-81's OWN DEVICE, APPLIED IN THE OTHER DIRECTION

§1.-81 ruled: *an absolute wall below the floating-point floor is not a wall — derive it, and use a
RELATIVE residual.* Here the situation is **mirrored**: a **relative** wall of `1e-8` sits **below
the solver's own achievable accuracy**, so it is not a wall either. The same doctrine gives the same
answer — **derive it from the thing that actually sets the floor**, which here is `dynatol.f`.

Per node, the decomposition's achievable absolute accuracy is bounded by the solver tolerance
amplified by the node's own coefficient scale:

```
    K_node  = sum of |coefficients| the node applies to simulated paths   (DERIVED, not typed)
    floor   = 2 * K_node * options_.dynatol.f          (two solves, differenced)
    ASSERT    max|decomposition error|  <=  max(floor, 1e-12)
```

`K_node` is computed **from the node's own decomposition**, never typed:
`AU_PI_GAP` → `100 + 1 = 101` → floor `2.02e-07` against an observed worst `8.72e-08`, **passing
with a factor of 2.3**. For a convolution node the geometric sum is included: `AU_U_GAP` →
`au_okun/(1 - au_u_rho)`.

⭑ **AND IT KEEPS ITS TEETH, WHICH IS THE ONLY THING THAT MATTERS ABOUT A WALL.** A genuinely
mis-transcribed node — a dropped `×100`, a wrong sign, a missing term — is wrong by an **O(1)
fraction of the terms**, i.e. `~1e-2` here, which is **five orders above the derived floor**. The
wall separates "the Newton stopped at 1e-9" from "the equation is wrong" and it is not close.

## §2 ⭑ AND THE EXPLANATION IS MADE FALSIFIABLE, NOT MERELY PLAUSIBLE

The solver account above is an **inference** from three identical numbers. §1.-107's rule —
*a diagnostic must reproduce the failure before it may explain it* — says that is not enough.

**So the instrument now measures the baseline's OWN identity residual directly**, on `s0` alone,
with no differencing: evaluate `AU_PI_GAP - 100*diff(log(AU_PQ)) + AU_PIBAR` on the no-shock path
and print it. If the solver account is right, that single number is **~8.7e-08** and it is the
common term the three arms share. **If it comes back at machine precision, the account is WRONG and
the node really is mis-transcribed** — which sends this back to K2 as originally written.

## §3 THE PREDICTIONS

| # | prediction | band |
|---|---|---|
| **P43-A** ⭑ | **THE FALSIFIER.** The baseline-only `AU_PI_GAP` identity residual is of the same order as the shared error, and is the thing the three arms have in common. | 1e-8 ≤ \|resid\| ≤ 1e-6 |
| **P43-B** | Every node passes its DERIVED floor, `AU_PI_GAP` included, and the run completes. | 0 asserts fire |
| **P43-C** | No node's error exceeds **10 %** of its derived floor except `AU_PI_GAP` — the ×100 bridge is the only large amplifier in the node table, which is why this node and no other fired. | ≤ 1 node above 10 % |
| **P43-D** ⭑ | **OPEN — carried over from P42-D, still unanswered because the run died.** How many of the 25 chains terminate at `AU_HH_COR`. **No band.** |
| **P43-E** | Carried from P42-C, unscored for the same reason: for the policy-rate legs the dominant non-AR driver is **`AU_U_GAP`, not `AU_PI_GAP`**. | `AU_U_GAP` share ≥ 0.60 |

## §4 THE KILL CLAUSES — written to kill on the SYMPTOM, which is §0's lesson

* **K1** — any battery token moves, or Check W drifts. **S-1: revert, record, stop.**
* **K2** — ⭑ **REPLACING P42's K2.** A node's identity assert fires against its **derived** floor
  ⇒ **STOP AND DIAGNOSE.** ⛔ The rule names **no** cause. Permitted outcomes: the node is
  mis-transcribed (fix it, record it); the floor derivation is wrong (fix *that*, record it); or
  something else entirely. **What is forbidden is proceeding without a diagnosis, and raising the
  floor without one.**
* **K3** — **P43-A comes back at machine precision.** The solver account in §0 is then wrong,
  §1's fix is unwarranted, and this whole rule is void — revert to P42's K2 and treat the node as
  mis-transcribed.
* **K4** — a chain fails to terminate within 6 hops ⇒ **(O) OPEN CHAIN**, reported, not truncated.
* **K5** — adding a node **after** seeing where a chain lands. **Forbidden** (P42 K4, carried).
* **K6** — any edit to `twin_baseline.m`, a block, or a shipped `.mod`. ⛔ **In particular: DO NOT
  TIGHTEN `dynatol.f` TO MAKE THIS PASS.** That is a solver-wide re-pinning, it would move battery
  numbers, and the record is **SEALED** — it is **S-1** and a Check W failure, for a cosmetic gain.
* **K7** — the same stage fails twice with different approaches. **S-4.**

## §5 DONE

1. `P43-A`'s falsifier measured and printed **before** the derived floor is trusted.
2. All 25 legs classified; the (M)/(O) counts reported honestly.
3. P42's five predictions scored where the aborted run permits, and **carried forward, marked
   unscored, where it does not** — an unscored prediction is recorded as unscored, never dropped.
4. Tokens and guards unchanged. Nothing committed. Production untouched.
