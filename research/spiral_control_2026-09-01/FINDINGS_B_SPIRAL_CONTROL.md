# FINDINGS — OPTION B EXECUTED: THE PF PHASE-2 NEGATIVE CONTROL IS RE-POINTED, AND E2 CLEARS ON THE MERITS

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 2b7a4e25 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->
<!-- twin: endo 330 (aux 65) | exo 115 | param 683 | mod_sha1 ef004854ab30 | COVERAGE 133/377 = 35.3 % -->

Prereg: `PREREG_B_SPIRAL_CONTROL.md`, written **before any edit**. Register §1.-248 (the
principal's ruling). Instrument: `dd_twin/model/pf_spiral_present.m` (new),
`dd_twin/model/pf_termpe.m` (four additive reporting fields),
`dd_twin/probes/pf_phase2_probe.m` (the control block).

> ## THE ONE-LINE RESULT
> **`PF PHASE-2 PROBE: PASS`.** The control is satisfied **on its merits** — measured directly,
> `AU_PQ`'s trend-off drift is parked at `p = 0.44770` between the two BGP rates, **+0.2977
> inside the pre-registered band**, so a control that tests the spiral **passes**. Nobody had to
> dismiss anything. **All seven predictions scored PASS.**

---

## §1 THE SCORECARD — EVERY PREDICTION, SCORED HONESTLY

| # | prediction | band | measured | ✓ |
|---|---|---|---|---|
| **P1** | `AU_PQ`'s live `p` | 0.4477 ± 0.002 | **0.44770** | ✅ |
| **P2** | the other five hosts | `p ≤ 0.05` | max `\|p\|` = **0.04137** (`AU_HH_COR`) | ✅ |
| **P3** | control **PRESENT** via **BAND**, token **PASS** | — | `ROUTE: BAND`, `PF PHASE-2 PROBE: PASS` | ✅ |
| **P4** | ⛔ **KILL** — no other phase-2 leg's verdict moves | exact | **2-line diff** (see §2) | ✅ |
| **P5** | `diff_legs` 136 legs IDENTICAL | exact | *"no leg changed — verdict, peak quarter or value. IDENTICAL."* | ✅ |
| **P6** | dims unchanged | exact | `endo 330 (aux 65) \| exo 115 \| param 683 \| ef004854ab30` | ✅ |
| **P7** | all controls pass; **C-B1/C-B3 visibly ABSENT** | exact | 7 of 7, and both visibly ABSENT | ✅ |

---

## §2 ⭐⭐⭐ P4 IS THE RESULT THAT MATTERS, AND IT IS STRONGER THAN THE PREDICTION ASKED FOR

P4 asked that no *other* leg's verdict move. What was measured is stricter: the pre-edit phase-2
report (run stamp `08:55:52`, the state at `HEAD`) and the post-edit one (`11:18:17`) differ,
**outside the control block that was deliberately rewritten, in exactly two lines**:

```
< run stamp: 2026-09-01 08:55:52          > run stamp: 2026-09-01 11:18:17
< PF PHASE-2 PROBE: FAIL                  > PF PHASE-2 PROBE: PASS — ...
```

**Every solve number is byte-identical** — LEG A's compile and variable map, LEG B's relative
residuals, LEG C's horizon error `1.284e-10`, the five-row staged attribution, the walled ladder,
the fixed-point contraction table, the terminal-condition table. ⭐ **That is a direct measurement
that the change is reporting-only**, not an argument that it ought to be. `[stated]`

⚠ **This is the leg the driver named as the session's real risk** (*"a control's verdict changing
is intended; anything else changing is not"*). It is clean.

---

## §3 THE INSTRUMENT, AND WHAT IT COST TO BUILD

### §3.1 THE BAND, AND WHY IT IS NOT TUNED

`PLO = 0.15`, `PHI = 0.85` — **written into the prereg before any edit**, derived from the five
**converged** hosts (`3.6 ×` the largest, `0.041355`) and **not** from `AU_PQ`. Any
`PLO ∈ (0.042, 0.447)` satisfies the same derivation. `[stated]`

| | margin to the nearest edge | measured |
|---|---|---|
| old (the classifier's 0.45 edge) | 0.0023 | `0.45 − 0.447705 = 0.002295` |
| new (`PLO = 0.15`) | 0.2977 | `min(0.4477−0.15, 0.85−0.4477) = 0.297705` |
| **improvement** | **130×** | **129.7×** |

### §3.2 ⭐⭐ THE NEW TEST IS A STRICT SUPERSET OF THE OLD — A PROOF, NOT A HOPE

`pf_termpe` refuses exactly when `min(|p|, |p−1|) ≥ 0.45`, i.e. **`p ∈ [0.45, 0.55]`**, and
`[0.45, 0.55] ⊂ [0.15, 0.85]`. **Every configuration that fired the old control fires the new
one**, so the control cannot have been weakened by this change. Controls **C-B2** (`p = 0.45`) and
**C-B5** (`p = 0.55`) test it numerically at both classifier edges. The exception route is **kept**
rather than replaced, and the route that fired is printed.

### §3.3 THE CONTROLS, AS PRINTED INTO THE REPORT EVERY RUN

```
C-B1  synthetic p = 0.02 (converged to REAL)    -> ABSENT, control FAILS   : true
C-B2  synthetic p = 0.45 (pf_termpe lower edge) -> PRESENT                 : true
C-B3  synthetic p = 0.98 (converged to NOMINAL) -> ABSENT, control FAILS   : true
C-B5  synthetic p = 0.55 (pf_termpe upper edge) -> PRESENT                 : true
C-B6  mixed vector [0.02 0.4477 0.98 NaN] elementwise, NaN ABSENT          : true
C-B7  the LIVE band is the pinned [0.15, 0.85], not a caller's             : true
C-B4  live p re-derived from gObs/gR/gN in the same row, |err| 0.000e+00   : true
```

⭐ **C-B1 and C-B3 are the ones that matter**: they are the demonstration that this instrument can
say **no**. C-B4 is exact at `0.000e+00`.

### §3.4 THE LIVE TABLE

```
host                   cls               p     margin dist(0.45)  spiral
AU_HH_COR              REAL        0.04137   -0.10863     0.0919  ABSENT
AU_IB_M                REAL       -0.00000   -0.15000     0.0000  ABSENT
AU_IB_NM               REAL        0.03093   -0.11907     0.0687  ABSENT
AU_IH                  REAL        0.00634   -0.14366     0.0141  ABSENT
AU_N                   REAL       -0.00084   -0.15084     0.0019  ABSENT
AU_PQ                  REAL        0.44770    0.29770     0.9949  PRESENT
```

---

## §4 ⭐ A SMALL FINDING THE INSTRUMENT CAUGHT — IN THE DRIVER THAT SPECIFIED IT

The driver's §B.3 (and register §1.-248(3)) quote a `p` column that was **reconstructed** from the
report's `dist` as `p = dist·0.45`. That reconstruction is **sign-blind**, and the directly
measured field disagrees for two hosts:

| host | driver §B.3 | measured signed `p` | |
|---|---|---|---|
| **AU_N** | +0.00085 | **−0.00084** | ⛔ **sign differs** |
| AU_IB_M | 0.00000 | −0.00000 | sign lost at zero |
| AU_IH / AU_IB_NM / AU_HH_COR / AU_PQ | 0.00634 / 0.03091 / 0.04135 / 0.44771 | 0.00634 / 0.03093 / 0.04137 / 0.44770 | agree (4-dp rounding of `dist`) |

**`AU_N` and `AU_IB_M` sit marginally BELOW the real BGP rate, not above it.** ⛔ **Nothing turns
on it** — both are far outside the band on either sign, `P2` passes either way, and no verdict
moves. ⭐ **But it is exactly the failure mode that motivated storing `p` directly instead of
letting callers reconstruct it** (driver §D S1.1: *"a caller doing that arithmetic will eventually
get it wrong"*), and the caller that got it wrong was **the driver specifying the fix**. Recorded
because a sign-blind reconstruction that is harmless at `p ≈ 0` would not have been harmless at
`p ≈ 0.5`. `[stated]`

---

## §5 ⛔ WHAT WAS *NOT* CHANGED

**`pf_termpe`'s 0.45 classifier is untouched** — no threshold, no expression, no `error`. It is a
live safety assert on whether `PE*` may be pinned for a host, it protects every forward number the
twin reports, and it was behaving correctly throughout (§1.-248(4)). The only edit to `pf_termpe`
is **four additive reporting fields** (`p`, `gObs`, `gR`, `gN`) plus one `p` value appended to its
existing stdout line. §2's byte-identical solve numbers are the measurement that confirms it.

⭐ **A future reader must not come away thinking a safety wall was moved.** It was not. A separate
negative control stopped using that wall's exception as a proxy.
