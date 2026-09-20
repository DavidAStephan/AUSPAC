# ROW N2.2d — IS THE REFERENCE DOING ITS JOB? Measure only. ⛔ THE NO-SHOCK BASELINE IS NOT FLAT AT THE TERMINAL.
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-19
     ⚠ PRODUCTION's stamp. Claims are against the dd-form twin at the REVERTED L106A state (consumption_joint.mod 8a0a94e621fc). -->

<!-- ⛔ MEASURE ONLY: ONE no-shock MCE solve (relres 7.195e-16). No .mod edit, no recompile, no parameter change.
     Probe dd_twin/probes/n22d_uref_baseline.m; evidence ROW_N2_2d/. Prompted by the principal's question
     "have we cross-checked the production version for clues?" -- the answer was no, and it broke the row open. -->

## 1. The production cross-check that prompted this

```
production:  pv_anchor_ugap = rho*pv_anchor_ugap(-1) + (1-rho)*u_gap        <- reads u_gap DIRECTLY
twin (MCE):  AU_PV_ANCHOR_U = 0.995*(-1) + 0.005*(AU_U_GAP - X_AU_UREF)/100
```

`grep -c 'UREF|_uref|u_ref'` on `dynare/au_pac.mod` = **0**. **Production has no reference machinery at all.**
`X_AU_UREF` is a **twin-only workaround** (ROW 10.2r) for the twin's parked u-gap level, because production is
solved around its steady state so its `u_gap` *is* already the deviation.

⇒ Everything N2.2a2 / N2.2b / N2.2c ruled out — the anchor's speed, the reference's level — are properties of a
device **production does not have**. The right question was never "how should this device be tuned" but "is it
working".

## 2. ⛔ IT IS NOT. The measurement (MCE no-shock path, LEVELS)

Resolved baseline: `res_carry=hosts`, `res_window=12`, `res_decay=1`, `trend=1` — **the defaults**, i.e. exactly
§1.-428's configuration. (`pf_exhibit_setup:81` calls `twin_baseline(2*T)` with no options.)

| q | `AU_U_GAP` | `X_AU_UREF` | gap (pp) | **no-shock `AU_RW_L`** |
|---|---|---|---|---|
| 1 | −0.6281 | −0.6281 | **−1.7e−07** | 0.0616 |
| 10 | −1.0886 | −1.0886 | **−1.7e−07** | 0.0498 |
| 25 | −1.0232 | −1.0238 | +0.0007 | 0.0326 |
| 100 | −0.9908 | −0.9981 | +0.0073 | 0.0350 |
| 160 | −0.9504 | −0.9950 | +0.0447 | 0.0630 |
| **200** | **−1.0119** | **−0.7741** | **−0.2377** | **0.1401** |

⭐⭐⭐ **THE DEVICE WORKS AWAY FROM THE TERMINAL AND FAILS AT IT.** The two paths agree to **1.7e−07 pp** at
Q1–Q10, drift apart monotonically from Q25, and in the **last 40 quarters move in OPPOSITE directions**
(`AU_U_GAP` −0.950 → −1.012 while `X_AU_UREF` −0.995 → **−0.774**), opening a **−0.2377 pp** referenced slack.

⭐⭐⭐ **AND THE NO-SHOCK REAL WAGE GAP MORE THAN DOUBLES — ON A PATH WITH NO SHOCK**: `AU_RW_L`
**+0.0630 @Q160 → +0.1401 @Q200 (×2.22)**, tracking `AU_PV_U` (−8.1e−04 → −2.5e−03) through the ×52.70 gearing.

## 3. ⭐ BY N2.2a's OWN CRITERION, THE MCE REAL-WAGE READINGS AT Q200 ARE UNRELIABLE

N2.2a established the rule and it needs no sizing to apply:

> *"A flat no-shock path is the licence to read that switch's ratios; a drifting one marks them UNRELIABLE."*

The MCE no-shock path is **not flat** in `AU_RW_L` at the scoring horizon. R70 put the LR3 wall at **exactly the
quarter where the reference mismatch is worst**.

## 4. ⭐⭐ WHY: A TERMINAL MISMATCH, NOT A LEVEL OR A SPEED

`X_AU_UREF` is the **drive-OFF** path (`pf_uref_twin`); the no-shock solve is the **drive-ON** path. Each carries
its **own terminal condition**, and those terminals are not the same object. Away from the terminal the two
coincide (1.7e−07); approaching it they must separate. This explains **every prior negative at once**:

- **MCE-only** (§1.-476) — the device is MCE-only; R0/HY use a frozen backward literal with no reference.
- **A faster anchor was ADVERSE** (§1.-477) — the forcing is a terminal artefact, not a lag to be caught up.
- **A constant reference offset cannot fix it** (§1.-478) — the mismatch is a **shape/terminal** problem, and a
  constant shift cannot correct a divergence that only opens near the terminal. ⭐ This also **vindicates the one
  route N2.2c left open** as the right one.

## 5. Sizing — and the caveat that keeps it an indicator

Residual slack −0.2377 pp × N2.2c's measured 4.959e−03 per pp ⇒ **~1.179e−03** against the measured `eps_c`
real-wage failure of **7.865e−04** — **ratio 1.50**, comfortably large enough to account for it.

⚠ **This applies a DEVIATION sensitivity to a LEVELS residual** — N2.2c measured a shift applied to *both* runs of
a pair, whereas this is a baseline-only mismatch. It is an **order-of-magnitude indicator, not a clean mapping**,
and the verdict in §3 deliberately does not depend on it.

## 6. Verdict and ownership

⛔ **The MCE real-wage LR3 failure is NOT a wage-block defect, and Phase N2 should not own it.** The wage block is a
locked amplifier faithfully reporting a contaminated baseline. The owner is the **reference device's terminal** —
adjacent to §1.-428 and the N1.0/N1.6 baseline family, not N2.2.

⇒ **The disclosure decision put to the principal after §1.-477 is PREMATURE and should be withdrawn**: one does not
disclose as a model property a number produced by a baseline that is not flat where it is read.

## 7. Limits

- `[stated]` the tracking failure, the opposite-signed terminal move and the doubling no-shock `AU_RW_L` — all read
  directly off one converged solve (relres 7.195e-16).
- `[inferred]` the **terminal-mismatch explanation** in §4. It fits the measured shape exactly (agreement far from
  T, divergence near it) but was **not** tested by re-solving `pf_uref_twin` at a different horizon. ⭐ **That is
  the decisive next test**: solve the reference at T and at 2T and compare the Q200 values — if the mismatch is
  terminal, they differ.
- Measured at **T=200 only**, on the **default** baseline. A different `res_carry`/`res_decay` may differ.
- One no-shock path; no arm was solved here.

---

# PASS 2 — THE TWO-HORIZON TEST. ✅ **PREDICTION CONFIRMED; §4's EXPLANATION MOVES `[inferred]` → `[stated]`.**

Re-run at **T=100** (`N22D_T=100`), so the terminal sits **at Q100**. Reference relres 7.570e-16. The prediction
was written into the probe header **before** the run: *"at T=100 the same quarter reads an order of magnitude or
more worse … if instead Q100 reads about the same at both horizons, the divergence is NOT terminal and §1.-479's
explanation is WRONG."*

## Same calendar quarter, two horizons

| q | slack @T=200 (pp) | slack @T=100 (pp) | × worse | `AU_RW_L` @T=200 | @T=100 | × |
|---|---|---|---|---|---|---|
| 1 | 0.000017 | 0.000299 | 18.1 | 0.0616 | 0.0618 | 1.00 |
| 10 | 0.000017 | 0.000247 | 14.9 | 0.0498 | 0.0555 | 1.12 |
| 25 | 0.000660 | 0.012200 | 18.5 | 0.0326 | 0.0443 | 1.36 |
| 50 | 0.001600 | 0.029800 | 18.6 | 0.0315 | 0.0554 | 1.76 |
| **100** | **0.007323** | **0.237800** | **32.5** | **0.0350** | **0.1393** | **3.98** |

**Q100 is 32.5× more contaminated when it IS the terminal**, and the no-shock real wage gap at that same quarter is
**3.98× larger**. Every quarter is 15–19× worse at the shorter horizon; the effect grows as the terminal nears.

## ⭐⭐⭐ THE SMOKING GUN: the contamination is indexed to the TERMINAL, not to the calendar quarter

| | `AU_U_GAP` | `X_AU_UREF` | slack | `AU_RW_L` |
|---|---|---|---|---|
| T=200 **@Q200** | −1.0119 | −0.7741 | **−0.2377 pp** | **0.1401** |
| T=100 **@Q100** | −1.0079 | −0.7701 | **−0.2378 pp** | **0.1393** |

**The two runs' terminal values agree to 0.04 % (slack) and 0.57 % (`AU_RW_L`)** — at completely different calendar
quarters, 100 quarters apart. Whatever horizon is chosen, **the last quarter carries the same ≈ −0.238 pp slack and
the same ≈ 0.139 real wage gap.** That is the signature of a terminal artefact and of nothing else.

## What this settles

- §1.-479's terminal-mismatch explanation is **confirmed**: `[inferred]` → **`[stated]`**.
- ⭐ **A terminal-clean reading of the no-shock `AU_RW_L` is ≈ 0.035** (Q100 at T=200, 100 q from the terminal), not
  the **0.1401** the T=200 terminal reports — so the Q200 baseline is **~4× contaminated**.
- The fix direction is validated: **solve the reference beyond the scoring window** so its terminal is not the
  quarter being read. No coefficient moves; no equation changes.

## ⚠ Still not established

- That solving the reference at `N = 2T` **removes** the contamination. It follows from the mechanism but is a
  prediction, not a measurement, and is N2.2e's to test.
- Blast radius: this is one no-shock path. **Every MCE reading at Q200 is now suspect**, not just the real wage —
  but how many of the 383 open D0 rows are affected is `[unverified]` and needs a battery.
- Measured at the **default** baseline only, and on the no-shock path only (no arm solved in either pass).
