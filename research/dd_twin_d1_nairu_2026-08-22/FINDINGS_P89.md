# FINDINGS P8 + P9 — the PF residual field split by horizon, and what happened when the horizon moved

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 009b4b95 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Rules `DECISION_RULE_P8.md` and `DECISION_RULE_P9.md`, both pre-registered before their runs and
**neither edited after**. Probes `dd_twin/probes/pf_horizon_probe.m` and
`pf_horizon_ext_probe.m` — **successors**, so `pf_fixedpoint_probe.m` and its §1.-109 report are
untouched. Production untouched; `res_carry` default `'none'`; no battery re-run; nothing shipped;
WALL T7 not re-scoped.

---

## PASS 8 — the split. Every prediction held, the point ones included.

| statistic (2T = 400) | `none` | `hosts`/12 | `hosts_real`/12 |
|---|---|---|---|
| WHOLE Q1–400 | 6.621e-16 | 6.945e-11 | 2.204e-10 |
| **INT Q1–380** | 4.948e-16 | **2.976e-11** | 7.359e-11 |
| **TERM Q381–400** | 6.621e-16 | **6.945e-11** | 2.204e-10 |
| **LEGC Q1–100** | 4.287e-16 | **4.458e-16** | 4.309e-16 |
| XC1 / XC10 | undef / undef | **Q148 / Q189** | Q123 / Q169 |
| fitted backward rate | — | **0.9584** | 0.9506 |

* **P-T0** reproduction — all three legs reproduced §1.-109 to six figures.
* **P-T1** the rate 0.9584 landed in the predicted [0.950, 0.968].
* **P-T2** XC1 = Q148 (predicted Q100–155, point Q126); XC10 = Q189 (predicted Q155–210, point Q180).
* **P-T3** INT = 2.976e-11 against a point prediction of **2.99e-11** — 0.5 % out on a 20-quarter
  extrapolation from four measured points.
* **P-T4** LEGC = 4.458e-16 — LEG C's own window sits at the control's floor.
* **P-T5** the control shows **no terminal run at all**.

### What the profile shows, and it is the thing a summary `relres` cannot say

`hosts`/12, worst-per-quarter ratio: a floor of 2–4e-16 from Q20 to Q120, then **one clean
geometric mode** — `AU_PQ_O` from ≈Q140, handing over to `AU_W_O` around Q340 — rising ×2.35 per
20 quarters, unbroken, for 260 quarters into Q400.

```
Q100 2.755e-16   Q200 1.157e-14   Q300 8.375e-13   Q380 2.976e-11
Q140 5.455e-16   Q240 6.391e-14   Q340 5.279e-12   Q400 6.945e-11
```

**So the answer to the question the pass was built to ask is: NO, it is not a truncation
statistic — and it is not global either.** The interior is not clean (2.976e-11), so the solve is
*not* accurate over everything anyone reports; but the field before ≈Q140 **is** at the floor, so the
degradation is not everywhere. It is **one wedge at the boundary reaching 250-odd quarters back**.

### The mechanism, and it is the twin's own comment

`pf_solve_twin` states a terminal wedge decays backward at **(1−ec)·β**. The measured 0.9584 at
β = 0.98 implies **ec = 0.0221** — a wage-host error-correction speed, in the block the wedge sits
in. Reach is then ~23.5 quarters per e-fold, and 274 quarters to fall the five orders from 6.9e-11
to the floor. That is the measured 274, not a fitted one: it is `ln(CLEAN1/q(T))/ln(r)`.

### ⚠ PASS 8's recorded verdict is clause 4, GLOBAL — and it fired on ONE quarter

`NOVER1` = 254 against `RUN1` = 253 at `CLEAN1` = the control's **maximum** (6.621e-16), the
tightest threshold that can be drawn. **The rule was not edited and the report was not rewritten.**
The suspicion was written into the successor rule as a falsifiable prediction (P-U5) instead.

---

## PASS 9 — the horizon moved, and the instrument broke before the question was answered

| leg | 2T | fp `relres` | q(T) | fixed Q1–400 | Q1–100 |
|---|---|---|---|---|---|
| `none` | 400 | 6.621e-16 | 6.621e-16 | 6.621e-16 | 4.287e-16 |
| `hosts` | 400 | 6.945e-11 | 6.945e-11 | 6.945e-11 | 4.458e-16 |
| `none` | 520 | **8.622e-07** | 8.622e-07 | **6.436e-16** | 4.251e-16 |
| `hosts` | 520 | **ERRORED** — seed missed the wall, 9.514e-10 | — | — | — |

* **P-U0** holds — both 2T = 400 legs reproduced PASS 8 exactly.
* **P-U4** holds — LEG C's window is at the floor in every leg that solved.
* **P-U5 holds, and decisively.** The single stray is **Q143, 7.016e-16 = 1.06 × CLEAN1, under
  CLEAN10, in `AU_PQ_O`** — *the ramp's own equation*. It is not a second source; it is the ramp
  emerging from the floor one quarter before the contiguous run's threshold crossing. The same test
  one order up is **exactly** contiguous (RUN10 = NOVER10 = 212).
* **P-U1 / P-U2 / P-U3 were NOT MEASURED.** The `hosts` leg at 520 never produced a fixed point.

### ⛔ The new blocker, and it is under the SHIPPED convention

**`none` at 2T = 520 reads `relres` 8.622e-07 against a 1e-10 wall** — nine orders worse than the
same control at 400 — and the profile says exactly where: **Q1…Q500 are entirely at the floor
(2–4e-16) and the whole of it is in ONE quarter, Q520, in `PE_MCE_AU_W`**, the wage host's MCE
present-value auxiliary. Not a ramp; a single terminal-quarter spike.

`T_valid` = 520 was ruled on `tot_parking`'s **demand-share** definition (§1.-94). **Nothing had
ever measured the PF fixed point there**, and it does not survive. So "a longer horizon with the
same report window" — the first-named candidate remedy — is blocked by something that has **nothing
to do with `res_carry`**, and it must be paid before the remedy can even be tested.

### ⚠ One horizon-comparable number under the carry, and it points the other way — `[inferred]`

The only object measured at both horizons under `hosts` is the **seed** solve (`pf_solve_ramp`, no
`termPE`): **1.268e-11 at 2T = 400** (§1.-107) → **9.514e-10 at 2T = 520** (this pass), a **75×
degradation for a 120-quarter extension**. If that carried to the fixed point it would be
`DECISION_RULE_P9.md` clause 3 — *the forcing accumulates, and the horizon remedy is dead*. It is
recorded as `[inferred]` and **explicitly not taken as the verdict**: it is a different object from
the one clause 3 tests, and it is one number.

### ⚠ PASS 9's clause list has a defect, recorded here and NOT edited

Its verdict token reads `OUT OF BAND — the wedge moved, but by less than the clause list resolves`.
That is **wrong as a description**: the wedge did not move, the leg **failed to solve**. The rule
has no clause for a leg that errors, so the `else` branch caught it and described it as a band
miss. Recorded for the successor: **every clause list over N legs needs an explicit leg-failure
clause**, distinct from VOID (which is about the control) and distinct from an out-of-band value.

---

## What is now settled, and what the two passes cost

**Settled.**
1. The fixed point's `relres` under the carry is **neither a truncation statistic nor a global
   degradation** — it is one boundary wedge reaching **≈250 quarters** back, decaying at
   **(1−ec)·β = 0.9584**, in the wage–price block, exactly as §1.-109 localised it.
2. **LEG C's own window is clean at the floor** (4.458e-16). So §1.-108's LEG C degradation
   1.510e-03 → 1.240e-02 is **not** residual-field contamination inside that window; it propagates
   through the terminal condition's **value** (`PESTAR`). ⚠ That is a **distinct debt** and it is now
   named rather than assumed.
3. PASS 8's clause-4 GLOBAL verdict **stands as recorded** and its substantive claim is **not
   supported by the evidence it read** (P-U5). The field says clause 3, backward propagation from
   the boundary.
4. **The horizon remedy cannot currently be tested**: the shipped control does not solve to the PF
   wall at the ruled `T_valid` = 520.

**Not settled, and reserved.** ⛔ Which convention ships, and whether WALL T7 should be re-scoped —
`DECISION_RULE_H.md` clause 1, the principal's, untouched by both passes.

**Method.** Six pre-registered predictions in PASS 8, all six held, three of them numeric point
predictions from a four-row extrapolation. Six more in PASS 9, three held, three unmeasurable
because the instrument failed — and the failure is reported as a failure rather than as a band miss.
The one thing that would have been easy and wrong: reading PASS 8's clause-4 token as the finding.
