# ROW N2.3 — THE DEBT RULE. Measure only; RULED, no model change.
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-19
     ⚠ THAT STAMP IS PRODUCTION'S (dynare/au_pac.mod, REGIME=0) — the form CLAUDE.md's investigation
     protocol item 5 asks for. THIS DOCUMENT'S CLAIMS ARE AGAINST THE dd-form TWIN:
     dd_twin/model/consumption_joint.mod 8a0a94e621fc. Both are recorded so neither is mistaken for the other. -->

<!-- workflow §3 Phase N2 row N2.3. ⛔ MEASURE, NO BATTERY, NO MODEL CHANGE.
     Object: "Measure AU_W_G_GAP at Q200 on every temporary arm × 3 regimes from L106A's report (printed by W0.1).
     If it returns and settles: RULED, no change... If not: ECB-MC's tax-rule form — the tax gap reacts to the
     debt-ratio gap with a speed that gives a half-life < 50 q, pre-registered with its /100 bridges."
     Exit: "AU_W_G_GAP settled inside tolerance on every temporary arm in every regime."
     Kill: "D3; a fiscal-arm class cell leaving its band on the wrong side."
     ⚠ Measured on the N2.1-applied tree (consumption_joint.mod 8a0a94e621fc). If N2.1 reverts, re-take. -->

## 0. ⚠ THIS ROW COULD NOT PRE-REGISTER ITS MEASUREMENT, AND SAYS SO

The workflow specifies N2.3's measurement as a **read of a battery that had already run** (`L106A`, 2026-09-19
16:26). There was therefore no prediction to register before the numbers existed, and **no prereg discipline is
claimed for §§1–4 below**. What §6 registers instead is a *forward* prediction — a falsifiable threshold that the
next battery tests. That is the only pre-registered content in this row.

## 1. The brief this row was given, and why it was already wrong

§1.-471 promoted `AU_W_G_GAP` to an LR3 wall and measured it **on one arm** (`eps_s`, pre-N2.1):
R0 +0.000391 PASS · HY −0.000129 PASS · **MCE +0.014975 FAIL**. From that single arm it re-briefed this row as
*"the rule largely exists and largely works; its question is why MCE only, and its target is a parked LEVEL not a
speed."*

**Both halves of that brief are refuted by the full 14-arm battery.**

- ⛔ **Not "MCE only".** Across the 8 temporary (LR3) arms × 3 regimes, `AU_W_G_GAP` fails **11 of 24**:
  **R0 2 · HY 3 · MCE 6**. (These are exactly the 11 `LR_OPEN` rows `lr_pin.txt` carries for the object.)
- ⛔ **`eps_s`/MCE — the single arm the brief was built on — now PASSES** (+0.009525 vs a 0.010 floor). N2.1's
  landing healed it. The row's briefing case no longer exists.
- ⛔ **"A parked level, not a speed"** is the wrong way round in MCE: the median half-life there is **628 q**.
  It is *both*, and the speed is the part that discriminates between regimes.

⭐ **The lesson is §1.-471's own, generalised:** a one-arm measurement named a regime pattern that a 24-row
measurement does not support. The re-brief was written from the arm that happened to be in the mini set.

## 2. What was measured

`research/model_build/programmes/dd_form_production_2026-09-16/ROW_N2_3/n23_debt_rule_measure.py` — MATLAB-free, re-runnable against any
`lr_probe.m` report; output frozen at `ROW_N2_3/n23_measurement.txt`. Source: `dd_twin/probes/lr_neutrality_report.txt`
(`L106A`, `T=200`, settlement window 40, 12-field format, **scoreable as D0** — no `DIAGNOSTIC` suffix).

### T1 — the literal object

| regime | PASS | FAIL | worst row |
|---|---|---|---|
| R0  | 6 | 2 | `eps_pibar_au` +0.009824 (inside the band, **MOVING**) |
| HY  | 5 | 3 | `eps_pibar_au` +0.027019 (2.7× floor) |
| MCE | 2 | 6 | **`eps_pibar_au` +0.216033 (21.6× floor)** |

⇒ **The workflow's exit test is NOT met.** N2.3 does not close on branch 1.

### T2 — the gearing: `AU_W_G_GAP` carries no parked level of its own

OLS across all 24 LR3 rows:

```
AU_W_G_GAP  =  +0.000147  +  8.367 · AU_Y_GAP        R² = 0.9545   (n = 24)
```

- The **intercept is 0.015× the floor** — the debt block contributes essentially **no parked level of its own**.
- The gearing is **the same on passing and failing rows** (median |W/Y| **7.59** where the object passes,
  **6.31** where it fails). A ratio that does not change between the two is a **structural property of the fiscal
  block, not a symptom of the failures**.
- **10 of the 11 failures are `W_G` ONLY**: `AU_Y_GAP` sits comfortably inside its own identical 0.010 floor
  (0.14×–0.65×) while `AU_W_G_GAP` is 1.0×–2.9× outside. Only `eps_pibar_au`/MCE has both outside.
- Implied budget: for `AU_W_G_GAP` to sit inside 0.010, `|AU_Y_GAP| ≤ 0.00120 pp` — **0.12× the floor LR3 applies
  to `AU_Y_GAP` itself**. The crossover in the measured table falls at 0.12×–0.14×, as that predicts.

⚠ **What this regression cannot do.** `AU_I_AU` fits almost as well (R² = 0.9295) and is not independent of
`AU_Y_GAP` (the Taylor rule ties them). The fit identifies **one common parked factor**, and **cannot say whether
its carrier is the output gap or the policy rate**. The claim that survives is the one that does not need the
carrier named: **the debt block adds no parked level of its own** (intercept ≈ 0, R² 0.95).

### T3 — the speed, by regime

| regime | decaying rows | median half-life |
|---|---|---|
| R0  | 5/8 | **18.9 q** |
| HY  | 4/8 | **42.2 q** |
| MCE | 5/8 | **628.3 q** |

## 3. ⭐ THE CLINCHING ARGUMENT: A REGIME-INVARIANT COEFFICIENT CANNOT CAUSE A 33× REGIME GAP

The workflow's branch 2 is *"ECM-MC's tax-rule form — the tax gap reacts to the debt-ratio gap with a speed that
gives a half-life < 50 q"*. Three separate findings each independently rule it out:

1. **The rule already exists and already has that form.** `consumption_joint.mod:2595`
   `AU_TAU_G_GAP = (1−ρ₁)·AU_TAU_G_GAP(−1) − τ_y·AU_Y_GAP + ρ₂·AU_B_G + ρ₁·κ·AU_W_G_GAP(−1)` — the last term
   *is* "the tax gap reacts to the debt-ratio gap", with `ρ₁ = 0.1`, `κ = au_kappa_wG_stab = 0.25`.
2. **Its acceptance is already met where the rule is free to act.** Half-life **18.9 q (R0)** and **42.2 q (HY)**,
   both **< 50 q**. Branch 2's remedy is a **no-op** in two of three regimes.
3. **⭐ The fiscal block is byte-identical across regimes.** The tax rule (`md5 bbce9975…`), the debt identity
   `AU_W_G_GAP = AU_B_G + AU_W_G_GAP(−1)·exp(−(au_g_y+au_pi_ss)/100)`, and all four parameters
   (`au_rho_stab_1=0.1`, `au_rho_stab_2=0.1`, `au_kappa_wG_stab=0.25`, `au_tauG_ygap=0.05`) are **identical in
   `consumption_joint{,_hyb,_pf,_mce}.mod`**. A defect that is **33× worse in MCE than in R0** therefore **cannot
   be located in a fiscal coefficient, and cannot be cured by changing one.**

⛔ **And tuning `κ` would not work even on its own terms.** At the rule's fixed point the parked ratio scales as
`w* ∝ 1/[(1−δ)(1+ρ₂/ρ₁) + κ]` with `δ = exp(−(0.5526+0.625)/100)`, i.e. `1/(0.0234 + κ)`. Bringing
`eps_pibar_au`/MCE from +0.216 inside 0.010 needs the denominator ×21.6 — **`κ ≈ 5.9, twenty-four times its
calibrated value**. That is tuning to the wall, which the charter forbids (CLAUDE.md coefficient policy; the same
ground on which N2.1 refused to raise `theta_nfa`, §1.-472).

## 4. VERDICT — **RULED: no change to the debt rule. The 11 OPEN rows are re-owned, not fixed.**

`AU_W_G_GAP`'s LR3 failures are **not a fiscal defect**. They are the real block's residual parked gaps, reported
through a **×8.37 amplifier**, and in MCE additionally slowed by the forward-regime mode that **N2.2 already owns**
(§1.-462, §1.-474). The correct action is to re-own the 11 `LR_OPEN` rows, not to re-derive a rule that is present,
correctly formed, and already inside its own acceptance wherever the regime lets it act.

- `lr_pin.txt` already owns all 11 as `Phase N2` — **no pin edit is required or made.**
- ⭐ **`AU_W_G_GAP` is promoted in role: it is the programme's most sensitive parked-level detector.** Precisely
  because of the ×8.37 it fires on residual parking that `AU_Y_GAP`'s own floor misses — 10 of its 11 failures are
  invisible on `AU_Y_GAP`. **It must not be demoted or widened**; that would discard the best sensor LR3 has.

## 5. ⚖ ONE QUESTION IS REFERRED TO THE PRINCIPAL, AND DELIBERATELY NOT SETTLED HERE

LR3 gives a **stock ratio** (`AU_W_G_GAP`, %GDP) and a **flow gap** (`AU_Y_GAP`, pp) the **same absolute 0.010
floor**, while the stock integrates the flow with a measured gearing of **8.37**. The stock wall is therefore ~8×
tighter *in flow terms* than the wall LR3 applies to the flow itself. Whether that is intended is a **convention
question** (ECB-MC / FR-BDF), not a measurement question.

⚠ **This row does NOT answer it, and does not touch the floor.** Deciding a tolerance *after* seeing which rows it
would excuse is exactly the hazard N3.2's kill clause names — *"a definition chosen after the number is known"*.
Both readings are recorded for the principal:

- **Keep 0.010.** The gearing is real economics: a small permanent flow gap *does* produce a large permanent debt
  ratio, and LR3 exists to catch permanent shifts. The tight effective floor is the point.
- **Scale it.** The two objects are different unit classes; an absolute floor shared between a flow and its
  integral is the project's classic 100×-seam error in a milder dress, and it makes the debt row fail for
  arithmetic reasons on rows where nothing fiscal is wrong.

⚠ **Under either reading this row's verdict is unchanged** — no fiscal coefficient moves either way. The question
affects only how the 11 rows are *scored*, never what causes them.

## 6. PRE-REGISTERED, FOR THE NEXT FULL BATTERY (the only pre-registered content in this row)

**P1.** The gearing is structural, so it holds out of sample: on the next full battery's LR3 rows,
`AU_W_G_GAP` passes its 0.010 floor **iff `|AU_Y_GAP| ≤ 0.0012 pp`**, with at most 2 of 24 rows misclassified.
*Falsified by:* ≥ 3 misclassifications, or a refitted gearing outside 7.0–9.7 (±15 %).

**P2.** `AU_W_G_GAP` is a leading indicator for N2.2b: any N2.2b candidate that genuinely shortens the MCE mode
**lowers the MCE median half-life of `AU_W_G_GAP` below 628 q** and heals ≥ 2 of its 6 MCE rows.
*Falsified by:* an N2.2b candidate that passes its own `AU_K`/`AU_KB_NM` acceptance while `AU_W_G_GAP`'s MCE rows
are unchanged — which would mean the two slow modes are **different modes**, and N2.2 does not in fact own these 11.

⭐ **P2 is this row's real hand-off, and it is cheap:** `AU_W_G_GAP` is printed in every LR report and needs no
MATLAB, so N2.2b gets a second, independent acceptance reading for free. ⚠ Per §1.-474's finding, read it **beside
the level, never as a ratio alone** — on a parked object a ratio measures approach-to-park.

## 7. Limits of this row — what it did not measure

- **`[unverified]` — the carrier.** §2's caveat: the common parked factor is not resolved between `AU_Y_GAP` and
  `AU_I_AU`. Resolving it needs a battery that switches one channel, which is **N2.2b's**, not this row's.
- **`[unverified]` — the residual 4.5 %.** R² = 0.9545 leaves a small component unexplained; the fixed-point
  algebra attributes only ×2.93 of the ×8.37 to the direct output-gap legs
  (`au_alpha_bG_y = 0.3` plus `au_tauG_ygap/au_rho_stab_1 = 0.5`), with the balance in the interest-cost term and
  the other tax gaps (GST/PAYG/CIT/REV_RES), **none of which is in the LR report**. The verdict does not rest on
  that decomposition — it rests on the near-zero intercept, which needs no decomposition.
- **`[assumed-absent]` — D3 and the fiscal class cells.** The row's stated kill clauses are full-battery objects.
  **No model change was made, so neither can have moved**; they are not re-measured and not claimed.

## 8. ⚠ AN OBSERVATION FOR W0.1's INSTRUMENT (not a defect claim)

R70's settlement test `|x(200) − x(160)| ≤ tol` is **absolute**, so an object parked at +0.216 and decaying with a
**1655-q half-life** moves only 0.0037 in 40 q and prints **settled** — `eps_pibar_au`/MCE scores `FAIL HDEP`, not
`FAIL MOVING`. **A very slow mode is indistinguishable from convergence under an absolute settlement test.**

⚠ **This is a disclosure gap, not an escape**: every such row is still caught by the band leg, so no row passes
that should not. Recorded so that nobody reads an absent `MOVING` token as evidence that an object has converged.
The three `MOVING` labels on `AU_W_G_GAP` are genuine; their absence elsewhere is not informative.
