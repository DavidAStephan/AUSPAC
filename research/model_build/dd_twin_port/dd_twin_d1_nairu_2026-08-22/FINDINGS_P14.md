# FINDINGS P14 — the horizon IS the object: the wedge is anchored to the boundary and translates with it

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 009b4b95 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Rule `DECISION_RULE_P14.md`, pre-registered and not edited. Probe
`dd_twin/probes/pf_wedge520_probe.m`, a sixth successor. Run at the **shipped defaults**
(`TOL_REL` = 1e-13 as re-pinned at §1.-112, **no per-leg override**). Nothing shipped.

## Every prediction held, and three of them were PASS 9's, written blind two passes earlier

| leg (2T) | `ok` | `iter` | fp `relres` | `q(T)` | **fixed Q1–400** | Q1–100 | fitted r |
|---|---|---|---|---|---|---|---|
| `none` @400 | true | 4 | 4.926e-16 | 1.886e-16 | 4.926e-16 | 4.077e-16 | — |
| `hosts` @400 | true | 3 | **6.945e-11** | 6.945e-11 | **6.945e-11** | 4.308e-16 | 0.9584 |
| `none` @520 | true | 4 | 6.612e-16 | 2.047e-16 | 4.420e-16 | 4.064e-16 | — |
| **`hosts` @520** | true | 3 | **7.777e-11** | **7.255e-11** | **4.360e-13** | 4.422e-16 | 0.9568 |

* **P-Z0a** — `none` @520 now reads **6.612e-16** in situ, where it read **8.622e-07** at
  `TOL_REL` = 1e-12. §1.-112's flip works at the shipped default, not just through an override.
* **P-Z0b ⚠ the real control** — `hosts` @400 reproduces **6.945e-11 exactly**. **The §1.-110 wedge
  was NOT a stopping-rule artefact**; had it shrunk, §1.-110's whole localisation would have needed
  restating and rule clause 5 gave that precedence.
* **P-Z1** (PASS 9's P-U1, verbatim) — `q(520)` = **7.255e-11** against 6.945e-11 at 400, inside the
  band [3e-11, 1.2e-10]. **The wedge is horizon-invariant**, 4.5 % larger over 120 extra quarters.
* **P-Z2** (P-U2, verbatim) — fitted backward rate **0.9568**, band [0.950, 0.968].
* **P-Z3 ⭑** (P-U3, verbatim, the decisive one) — the fixed Q1–400 window reads **4.360e-13**
  against a **point prediction of 4.2e-13**. **3.8 % out**, on a number extrapolated blind two
  passes earlier by compounding a decay rate over 120 quarters.
* **P-Z4** (P-U4, verbatim) — LEG C's window at the floor in all four legs.
* **P-Z5** — the `hosts` @520 **seed** goes **9.514e-10 → 1.572e-15**. This is what made the leg
  runnable at all.

## The profile proves the mechanism: the wedge TRANSLATES with the boundary

`hosts` @520, every 20 quarters — a floor of 2–3e-16 to Q220, then the same single geometric mode
(`AU_PQ_O` handing to `AU_W_O`), anchored at Q520:

```
Q220 2.175e-16   Q300 5.140e-15   Q400 4.360e-13   Q480 1.327e-11
Q260 9.711e-16   Q340 3.291e-14   Q440 2.407e-12   Q520 7.255e-11
```

Against `hosts` @400, whose same mode ran `Q140 5.455e-16 … Q400 6.945e-11`. **The entire ramp moved
forward by ≈120 quarters** — the crossover `XC1` goes **Q143 → Q254**, +111 for a +120 extension.
The wedge is anchored to **T**, not to calendar time, and its size at the boundary is a per-period
property. That is exactly what a **fixed boundary property with finite backward reach** means, and it
is what PASS 9 pre-registered and could not test.

## ⇒ Verdict: clause 1, THE HORIZON IS THE OBJECT

Pushing the boundary out cleans the report window at a **measured** rate: the Q1–400 window goes
**6.945e-11 → 4.360e-13**, a factor of **159** against the predicted 0.9584¹²⁰ = 6.0e-3 (i.e. 165).
So the named remedy — *a longer horizon with the same report window* — **works**, and the arithmetic
for how much longer is now measured rather than assumed.

⚠ **A finding and a recommendation, NOT an adoption.** It does not settle which convention ships;
that is `DECISION_RULE_H.md` clause 1 and remains the principal's, untouched by nine passes.

## What this does and does not clear

**Does**: the carried-residual convention's *residual-field* cost at any reported horizon, provided
the solve runs long enough. At 2T = 520 the whole Q1–400 window sits at 4.360e-13 and LEG C's own
window is at the double-precision floor.

**Does not, and this is the next test.** §1.-107's kill was **LEG B** (the shocked solve consuming
`PESTAR`, 5.153e-10 against 1e-10), not the no-shock fixed point — which passed then and passes now.
**Two things have changed since**: `TOL_REL` is 1e-13, and the horizon can now reach 520. Whether
LEG B clears under either or both is unmeasured, and it is the precise next question. ⚠ It requires
running the convention's own battery, which is adoption territory — so it needs the principal's
ruling first, or an explicitly report-only pass that changes no default.

**Also open**: 520 is the ruled coarse `T_valid`, a **demand-share** criterion. Using 2T = 520 as a
production horizon needs that validity re-examined, which is a separate debt from PF solvability
(§1.-110/-112 established they are different questions).

## Method note

PASS 9 wrote P-U1/P-U2/P-U3 with numeric bands and a point prediction, then **could not run them**
and recorded them `UNMEASURED` rather than quietly dropping them. Five passes later the obstacle was
removed for an unrelated reason and they were scored **verbatim, bands unchanged**. All three held,
and the point prediction landed within 3.8 %. **A prediction that cannot be tested yet is worth
writing down anyway** — provided it is recorded as unmeasured rather than as false, which is exactly
what rule P9 clause 5 (the leg-failure clause) was added for.
