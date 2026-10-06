# PREREG — OPTION B: RE-POINT THE PF PHASE-2 NEGATIVE CONTROL AT WHAT IT MEANS

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 2b7a4e25 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->
<!-- twin: endo 330 (aux 65) | exo 115 | param 683 | mod_sha1 ef004854ab30 | COVERAGE 133/377 = 35.3 % -->

⛔ **WRITTEN BEFORE ANY EDIT.** Register §1.-248 (the principal's ruling, "implement B"). The band
below is fixed **here**, in advance, with its derivation, because §D S1.3 of the driver names this
as the one place in the session where tuning could enter unnoticed.

---

## §0 THE PREMISE CHECK — DONE FIRST, AND ALL SIX PREMISES ARE TRUE

Three of the previous driver's premises were false, so the driver's own §C was re-measured before
planning. Every claim held. `[stated]`

| premise | driver says | measured | ✓ |
|---|---|---|---|
| head | `ad29a08c` + one docs commit, tree clean | `2b7a4e25`, tree clean, one ahead of `ad29a08c` | ✅ |
| guards | 13 PASS + A GREEN + H + Q; X 1 OPEN `beta_ct`; Z FAIL 33; U PASS; W FAIL | identical, all 17 | ✅ |
| twin dims | `endo 330 (aux 65) \| exo 115 \| param 683 \| ef004854ab30` | identical (`check_repoint_readiness`) | ✅ |
| coverage | 133/377 = 35.3 % | `CHECK C: PASS`, `133/377 = 35.3 %` | ✅ |
| walls | 0.0004 / 0.0072 / 0.0066 | identical, `WALLS PASS` on all three pairs | ✅ |
| PF | 1 abort, control did not fire, `AU_PQ` dist **0.9949** | identical in `pf_phase2_report.txt:97` | ✅ |
| the 3 blocked exhibits | tokens from 01:18-01:19 | `01:18`, `01:19`, `01:19` | ✅ |

⚠ **ONE IMPRECISION, corrected here rather than carried:** the driver cites `pf_monetary_irf.m:30`
without a folder; the file is `dd_twin/parity/pf_monetary_irf.m`, and the assert is at **:29-30**.
Nothing turns on it.

### §0.1 §B.3's TABLE RE-DERIVED FROM THE REPORT ON DISK, NOT COPIED

The driver's `p` column is not quoted anywhere in the artefacts — it is *derived* from `dist`. So it
was re-derived independently, from `pf_phase2_report.txt:92-97`, using
`p = dist*0.45` (all six hosts classify `REAL` on the trend-off path, where `gR = 0`):

| host | `dist` (on disk) | `p = dist*0.45` | driver's §B.3 | agree |
|---|---|---|---|---|
| AU_N | 0.0019 | 0.000855 | 0.00085 | ✅ |
| AU_IB_M | 0.0000 | 0.000000 | 0.00000 | ✅ |
| AU_IH | 0.0141 | 0.006345 | 0.00634 | ✅ |
| AU_IB_NM | 0.0687 | 0.030915 | 0.03091 | ✅ |
| AU_HH_COR | 0.0919 | 0.041355 | 0.04135 | ✅ |
| **AU_PQ** | **0.9949** | **0.447705** | **0.44771** | ✅ |

⭐ **The measurement the ruling rests on is confirmed from the artefact, independently of the prose
that reports it.**

---

## §1 THE OBJECT, AND THE ONE BOUNDARY

**LICENSED:** re-point the **negative control** at `dd_twin/probes/pf_phase2_probe.m:360-419` from
the binary proxy (*does `pf_termpe` throw?*) to a direct, continuous test of the thing it means
(*is a host's trend-off drift still parked between the two BGP rates?*).

⛔ **NOT LICENSED, and it is the single most important line in this file:**
**`dd_twin/model/pf_termpe.m`'s `if ~(min(...) < 0.45*gap)` classifier and its `error(...)` are NOT
being touched.** That is a live safety assert deciding whether `PE*` may be pinned for a host; it
protects every forward number the twin reports and it is behaving correctly. The defect is that a
**separate** control used its exception as a **proxy** for a question it was never asked.

**The one edit to `pf_termpe` is purely ADDITIVE** — new reporting fields on `tbl`, no logic.

---

## §2 THE BAND — FIXED HERE, DERIVED, NOT TUNED

> ### `PLO = 0.15`, `PHI = 0.85`

**Derivation, from §0.1's measurement and nothing else.** On the trend-off path the five hosts that
**have** converged to a BGP rate sit at `p ≤ 0.041355` (`AU_HH_COR`). **`0.15` is 3.6× the largest
of them** — comfortably above the observed "converged" scale, so a host must travel a long way
toward a rate before this control calls the spiral gone. `0.85` is its mirror, `1 − PLO`, because
the test is two-sided: a host converged to the **nominal** rate is equally "not parked between".

⛔ **IT IS NOT DERIVED FROM `AU_PQ`.** `AU_PQ`'s own `p = 0.4477` played no part in choosing either
edge, and would not have changed them: any `PLO ∈ (0.042, 0.447)` is consistent with the same
derivation, and `0.15` was picked as ~3.6× the converged scale, not as a distance from `AU_PQ`.

**The headroom this buys — the point of the whole exercise:**

| | margin to the nearest edge |
|---|---|
| old (the classifier's 0.45 edge) | **0.0023** |
| new (`PLO = 0.15`) | **0.2977** |
| improvement | **130×** |

⚠ **THE BAND IS TYPED AND PINNED, NOT RE-DERIVED EACH RUN.** A threshold re-derived from the thing
it tests can be defeated by a global drift and would never fire. The **margin** is printed every
run instead, so the next marginal move is visible *before* it crosses (§1.-228's instrumentation
doctrine — the only reason today's knife-edge was catchable at all).

### §2.1 ⭐⭐ A DERIVED PROPERTY, AND IT IS WHY THIS CANNOT WEAKEN THE CONTROL

`pf_termpe` throws exactly when `min(|gObs−gR|, |gObs−gN|) ≥ 0.45·|gN−gR|`. In `p` units that is
`min(|p|, |p−1|) ≥ 0.45`, i.e. **`p ∈ [0.45, 0.55]`**. Since

> **`[0.45, 0.55] ⊂ [0.15, 0.85]`**

the new test is a **strict superset** of the old one: *every* configuration that made the old
control fire also makes the new one fire. **The control cannot become weaker than it was**, and
that is a proof, not a hope. Controls **C-B2** and **C-B5** test it numerically at both classifier
edges.

---

## §3 WHAT THE CONTROL ASSERTS

**The spiral is PRESENT for a host iff `p ∈ [PLO, PHI]`.** The control **PASSES** when the spiral is
PRESENT for at least one host — which is the old semantics exactly, since `pf_termpe` threw on the
first host it could not classify. It **FAILS** (`allpass = false`, as now) when **no** host is
parked, which is the genuine *"healed silently"* event the control was built to catch.

**Two routes, both count, and the route is reported:**

| route | fires when | meaning |
|---|---|---|
| **EXCEPTION** | `pf_termpe` throws `near NEITHER` | spiral present (and unclassifiable) |
| **BAND** | some host's `p ∈ [0.15, 0.85]` | spiral present (and classifiable) |

⭐ A change in **which** route fires is itself information and is printed.

**The margin, signed, one number:** `margin = min(p − PLO, PHI − p)`. `margin ≥ 0` ⇔ PRESENT, and
`|margin|` is the distance to the nearest edge. For `AU_PQ` today:
`min(0.4477 − 0.15, 0.85 − 0.4477) = min(0.2977, 0.4023) = 0.2977` — the 130× figure above, which
is therefore a **consequence** of the definition and not a separate claim.

---

## §4 THE CONTROLS — A CONTROL THAT CANNOT BE SEEN TO FAIL PROVES NOTHING (§1.-56)

The band test is a **pure function**, `dd_twin/model/pf_spiral_present.m`, with a self-test that
runs **every time the probe runs** and prints into the report. Five controls, not the four the
driver requires:

| | control | must |
|---|---|---|
| **C-B1** | synthetic `p = 0.02` (converged — the observed scale of the other five hosts) | **ABSENT** ⇒ the control would FAIL |
| **C-B2** | synthetic `p = 0.45` (the classifier's LOWER edge) | **PRESENT** ⇒ the control would PASS |
| **C-B3** | synthetic `p = 0.98` (converged to the NOMINAL rate) | **ABSENT** — the band is two-sided and today's data never exercises the upper edge |
| **C-B4** | the live `AU_PQ` `p` re-derived from `gObs`, `gR`, `gN` read from the SAME `termpe_tbl` row agrees with the stored `p` to `< 1e-12` | catches a units or side-of-the-gap error in the new field |
| **C-B5** | synthetic `p = 0.55` (the classifier's UPPER edge) | **PRESENT** — closes §2.1's superset property at the edge today's data cannot reach |

⭐ **C-B3 and C-B5 matter more than they look.** Today's data only ever exercises the lower half.
An untested upper edge is exactly where a sign slip or a `1 − p` slip would hide.

---

## §5 PREDICTIONS — TO BE SCORED HONESTLY, WHATEVER THEY DO

| # | prediction | band | why |
|---|---|---|---|
| **P1** | `AU_PQ`'s live `p` is **0.4477 ± 0.002** | the number this whole ruling is built on | ⛔ **if it is not, §B is stale — STOP and re-read** |
| **P2** | the other five hosts sit at `p ≤ 0.05` | §0.1 | the "converged" scale the band is derived from |
| **P3** | the control reports **PRESENT** via the **BAND** route, and `PF PHASE-2 PROBE: PASS` | — | the whole point |
| **P4** | ⛔ **KILL:** no other phase-2 leg's verdict moves — LEG A, LEG B, LEG C, the walled ladder, the staged attribution rows, the fixed-point table | exact | this is a REPORTING change to one control. **If a *solve* moved, something else happened** |
| **P5** | `diff_legs` — **136 legs IDENTICAL** | exact | nothing in the backward regime is touched |
| **P6** | dims unchanged at `endo 330 (aux 65) / exo 115 / param 683` | exact | no variable, no parameter |
| **P7** | all five controls C-B1..C-B5 pass, and **C-B1/C-B3 visibly classify ABSENT** | exact | a control that never fails proves nothing |

⚠ **P4 IS THE REAL KILL CLAUSE.** The control's verdict changing is *intended*; anything else
changing is not. A `termPE` field added to a struct that some solve then reads would be exactly the
silent coupling P4 exists to catch.

### §5.1 KILL CLAUSES — WHAT REVERTS THIS STAGE

1. **P1 fails** ⇒ the ruling's premise is stale. Revert, write the finding, do not proceed.
2. **P4 fails** ⇒ a solve moved. Revert, attribute, do not ship.
3. **P5 or P6 fails** ⇒ the change is not confined to reporting. Revert.
4. **Any control C-B1..C-B5 fails** ⇒ the instrument is wrong; its verdict cannot be believed.
5. **The band is changed after seeing which value passes** ⇒ stop and write the finding instead.

⭐ Per §A.2: a stage that trips a stopping condition is **REVERTED, NOT SHIPPED — and the ladder
CONTINUES.** The only session-ending case is a revert that does not restore the green state.

---

## §6 WHAT THIS DELIBERATELY DOES NOT DO

- It does **not** change `pf_termpe`'s 0.45 classifier, its `error`, or `PE*`. `[stated]`
- It does **not** re-adjudicate §1.-225(3) (the trend-ON terminal-PE authorization). The retired
  trend-off derivation stays retired; this control still guards that retirement, and now guards it
  by measuring the pathology instead of by catching an exception.
- It does **not** touch `blocks/`, `data/`, `simulation/` or `twin_baseline`, so per §E a PF battery
  plus a full battery is the required evidence, not a `data/`-class re-derivation.
- It does **not** declare G10. ⛔ §1.-234 made it PROVISIONAL and the word is the principal's.
