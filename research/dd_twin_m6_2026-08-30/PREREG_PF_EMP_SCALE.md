# PRE-REGISTRATION — IMPOSE `au_emp_scale = 1`: the twin's only un-imposed long-run elasticity

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: endo 317 (aux 65) | orig_endo 252 | exo 109 | param 684 | mod_sha1 96411c2ead07 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-31, BEFORE the edit -->

## §0 THE CHANGE, AND WHY IT IS A CORRECTION RATHER THAN A DEVIATION

`employment.mod`'s O-target is `AU_N_tmp = au_emp_tar_const + au_emp_scale*AU_NSTAR_L(-1)`, and
`au_emp_scale` is **estimated by `dyn_ols`** (`employment.m:132`) at **0.996898039967119**.
Every other O-target in the twin tracks its trend one-for-one: `au_binv_scale` 1, `au_dwl_scale` 1,
`au_hh_ypot` 1, `au_pq_ulc` 1. **Employment is the only one left free.**

⭑ **This is a correction TOWARD production, not away from it.** `employment.m`'s own report says so:
*"Production imposes that unit elasticity BY CONSTRUCTION (its trend employment is an identity, not
a regression), and the twin's data does not reject it."* And CLAUDE.md's coefficient policy is
explicit — **"impose theory targets, estimate speeds and short-run dynamics"**. A long-run unit
elasticity of employment to trend employment is a theory target.

⛔ **THE ORIGINAL DECISION WAS SOUND FOR ITS PURPOSE AND IS FATAL FOR THIS ONE.** Leaving it free
proved that `AU_NSTAR_L` is the right driver (0.6661 on observed GDP against ~1.00 on trend
employment — *"the same data saying the second object is the right one"*). Over the 133-quarter
backward sample, 0.9969 is indistinguishable from 1. Over a **400-quarter deterministic forward
solve it is an unbounded gap**, and that is the model being built.
⭑ **The evidence is PRESERVED, not destroyed**: the free estimate is still run and REPORTED as a
comparator; only the imposed value enters the model.

## §1 THE MECHANISM, MEASURED END TO END

| step | measurement |
|---|---|
| `AU_NSTAR_L` drifts at | **4.485e-03/q**, constant (spread 0.00) |
| `AU_N`'s target drifts at | **4.472e-03/q** = 0.9969 × 4.485e-03 ✓ |
| ⇒ shortfall | **1.3e-05/q, forever** |
| ⇒ `AU_N_LEVEL = log(AU_N) − AU_NSTAR_L` | diverges **linearly** |
| ⇒ `AU_U_GAP = 100*(φ·LFP_GAP − AU_N_LEVEL)` | W3d4: deviation grows **6.356×** Q50→Q190 |
| ⇒ `au_w_slack*AU_U_GAP` drags wage growth | increasingly, every quarter |
| ⇒ `d(dlog AU_W)` | W3d3: grows **2.979×** |
| ⇒ `d(dAU_PQ_O) = d(dlog AU_W) − d(dAU_PROD_TR)` | W3d2: grows **1.453×** — the non-neutrality |
| ⇒ `PE_MCE_AU_PQ` cannot revert | W3e: ratio 0.58–0.84 against a 5e-2 wall |

⭐ **A CONSTANT drift error is invisible to the drift-SPREAD test and lethal to the GAP.** `AU_N`
scores **0.00** on the four-window spread — its drift is perfectly constant. It is constant at the
*wrong value*. That is why four earlier hypotheses of mine died: the terminal condition, the
de-anchoring loop (twice), and `AU_PROD_TR` (which W3d3 exonerated at 0.095).

## §2 IMPLEMENTATION

Impose the elasticity and **re-estimate the intercept against it** — the standard "impose the
cointegrating vector, estimate the constant" move. Leaving `au_emp_tar_const` at its jointly-fitted
value would shift the target's LEVEL and is not what is being tested.

## §3 PREDICTIONS

| | prediction | kill clause |
|---|---|---|
| **P1** | `AU_N`'s target drift becomes **4.485e-03**, matching `AU_NSTAR_L` to <1e-6 | still 4.472e-03 ⇒ the imposition did not reach the model |
| **P2** ⭐ | W3d4 `au_w_slack*AU_U_GAP` Q190/Q50 falls **6.356 → below 1** | still ≥ 2 ⇒ the gap has a second divergent source and the chain in §1 is incomplete |
| **P3** | W3d2 `AU_PQ` Q190/Q50 falls **1.453 → below 1** | — |
| **P4** | W3e's `AU_PQ` ratio improves markedly from 0.58–0.84 | no improvement ⇒ §1's chain is wrong end-to-end; report and stop |
| **P5** | ⚠ **IRF-MOVING. Legs WILL move and ratchets MAY.** Not batched with anything. | a **gate wall** fails ⇒ default 3.6, revert |
| **P6** | `param` **unchanged at 684** — the parameter still exists, only its value changes; `endo`/`exo` unchanged | any count moves ⇒ something other than a value changed |

## §4 DISPOSITION IF A RATCHET REGRESSES

⚠ This is **not** a port, so 3.4's "disclose and keep" does not automatically apply; nor is it
discretionary tuning, so 3.5's "revert" does not either. It is a **correction to a theory target
demanded by the project's own coefficient policy and required by a WALLED PF failure**. If
`TOTALGAP`/`INSIDE` regress I will **disclose and keep**, and name the legs — the twin's parity with
production is explicitly the lower priority (principal's ruling, 2026-08-31), and a model that
cannot solve forward is not made better by matching IRFs.
⛔ A **gate wall** failing is still a revert (3.6).

## §5 WHAT I AM NOT CLAIMING

- ⛔ **NOT** that the free estimate was wrong as evidence. 0.9969 against a theory value of 1, on a
  133-quarter sample, is a *confirmation* — the data does not reject unit elasticity. It is being
  imposed **because** the data does not reject it, not despite that.
- ⛔ **NOT** that this fixes W3e outright. `AU_RW_L`'s unit root (last/first step 0.953) is a
  separate, *flat* contributor and is untouched by this.
- ⛔ **NOT** that production is at fault anywhere here. Production imposes the unit elasticity by
  construction; this defect is the twin's alone.


---

# RESULT — ⛔ **P1 PASSED, P2 AND P4 FAILED. THE CHANGE IS KEPT; THE CAUSAL CHAIN IS WITHDRAWN.**

Run: cold pilot (`PILOT GATE: ALL PASS`, 0 aborts) then the PF battery (0 aborts), `NBPFF`.

| | prediction | measured | |
|---|---|---|---|
| **P1** | `AU_N` target drift → 4.485e-03 | **4.505e-03 → 4.488e-03 → 4.485e-03 → 4.489e-03** | ✅ **the shortfall is GONE** |
| **P2** | `au_w_slack*AU_U_GAP` 6.356 → below 1 | **6.350** | ⛔ **FAILED — essentially unchanged** |
| **P3** | `AU_PQ` drift 1.453 → below 1 | **1.459** | ⛔ FAILED |
| **P4** | W3e's `AU_PQ` ratio improves markedly | **0.8459** | ⛔ FAILED |
| **P6** | counts unchanged at 317/109/684 | unchanged | ✅ |

## ⛔ THE CAUSAL CHAIN IN §1 IS WITHDRAWN AT ITS SECOND LINK

§1 claimed: `au_emp_scale` shortfall → `AU_N_LEVEL` diverges → `AU_U_GAP` diverges → wage drag →
non-neutrality. **P1 proves the first link is fixed and P2 proves the third is unmoved**, so the
scale was **not** the cause of the gap divergence. The chain is wrong between them and is withdrawn
rather than patched.

## ⭐ THE CHANGE IS KEPT ANYWAY, ON ITS OWN MERITS

It is not kept because it helped the PF failure — it did not. It is kept because **P1 is a real
defect fixed**, on three independent grounds that stand without the chain:

1. `AU_N`'s target now drifts at **exactly** `AU_NSTAR_L`'s rate; before, it was short by
   1.3e-05/q **forever**, and that is a divergence in any long-horizon solve whatever else is true.
2. CLAUDE.md's coefficient policy: *"impose theory targets, estimate speeds and short-run
   dynamics."* A long-run unit elasticity is a theory target and this was the twin's only
   un-imposed one.
3. It is a correction **toward** production, which imposes the elasticity by construction — as
   `employment.m`'s own report already said.

⭑ **The evidence is preserved**: the free estimate is still computed and reported (0.996898),
CONTROL E2 asserts it stays within 5 % of 1 so that imposing it remains a *confirmation* rather
than an override, and the superseded paragraph is marked rather than deleted.

## ⛔ AND THE NEXT HYPOTHESIS I NAMED IS ALSO WRONG — CHECKED BEFORE SPENDING A RUN

`AU_U_GAP` and `AU_LFP_GAP` form a closed loop, so the gap's own AR root is
`au_rho_lfp + au_phi_lfp*au_alpha_lfp_u`. Measured from the compiled model:

    0.850000 + 0.5000 * (-0.150000) = 0.775000000     distance from a unit root: 0.225

**Comfortably stable.** The loop is not the divergence source either. ⭑ With a stable root, the
gap's DEVIATION can only grow if its FORCING grows — and the forcing is `AU_N_LEVEL`'s deviation
under the permanent shock. **That is the next measurement, and it is a new pre-registration, not a
continuation of this one.**

## WHAT IS NOW ESTABLISHED ABOUT THE REMAINING DEFECT

Six hypotheses are dead by measurement: the terminal condition; the de-anchoring loop (twice —
drift and reversion); `AU_PROD_TR`; `au_emp_scale`; and the `U_GAP↔LFP_GAP` loop root. What
survives is narrow and well-localised:

- the non-neutrality is **one host** (`AU_PQ`), in its **trending half** (`AU_PQ_O`), and the
  identity control now confirms `AU_PQ_O = log(AU_W(-1)) − AU_PROD_TR(-1)` to **2.309e-14**
- it enters through the **wage equation**, via `au_w_slack*AU_U_GAP`, whose deviation grows 6.35×
- `AU_PROD_TR` is exonerated (0.221), the D2 mining spillover is exonerated (0.044), and
  `AU_RW_L`'s unit root is a **flat** contributor (0.960) that cannot produce growth
- ⇒ the open question is exactly one thing: **why does `AU_N_LEVEL`'s deviation grow under a
  permanent shock, when `AU_N`'s target now tracks its trend exactly and the gap's own loop root
  is 0.775?**
