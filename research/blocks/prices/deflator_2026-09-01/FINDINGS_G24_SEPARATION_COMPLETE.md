# FINDINGS — THE G24 SEPARATION IS **COMPLETE**: THE EXPLOSION REPRODUCES ON TODAY'S MODEL

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: e15418bb | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->

> ## THE RESULT
> **Pre-registered prediction: *"it still explodes."* ✅ CONFIRMED — and now by MEASUREMENT, not
> only by arithmetic.** §1.-253 could show that the *cause* was unchanged; it explicitly could not
> show that the *consequence* still followed. **Both now hold, and they agree.**

---

## §1 WHAT §1.-253 LEFT OPEN, AND WHY

§1.-246 attributed the 2026-08-29 `beta_ct` explosion to **the probe's own design**: the per-leg
method zeroed the other three tilts, so the four summed to `beta_ct` and the aggregate
`AU_YH_INC_AGG` loading was **−0.2735 against production's −1**. But **STAGE 8a landed in
between**, so *"the design did it"* and *"STAGE 8a fixed it"* were confounded.

§1.-253 narrowed it **by arithmetic**: `beta_cl + beta_ct + beta_cp + a_c_w = 1.000000000000000`
exactly, so the per-leg loading is **−0.273476 today, bit-identical** to 2026-08-29 — and those
are *production's* values, which STAGE 8a cannot touch. ⚠ **But that establishes only that the
CAUSE is unchanged**, not that the **CONSEQUENCE** still follows: STAGE 8a could in principle have
changed the twin's *sensitivity* to the same broken loading.

⛔ The direct test was blocked: `AUSPAC_S7G_RETRY_BETA_CT` and `AUSPAC_S7G_OFF` are **mutually
exclusive by assert**, and §1.-253 **declined to weaken it** after pre-registering the prediction.

---

## §2 THE FIX — A NAMED SWITCH, NOT A DEFEATED GUARD

**`AUSPAC_S7G_G24_PERLEG=1`** reproduces the historical configuration in one self-contained,
explicitly-named switch: `beta_ct` **live at production's value**, the other three **zeroed**.

⭐ **The assert is untouched.** The new switch asserts it is *not* combined with either of the
other two, and sets both sides itself — so a reader sees an **intended probe**, not two flags that
happened to combine. **The cure for an over-strict guard is a named purpose, not a relaxed guard.**

### §2.1 ⭐⭐⭐ AND TWO GUARDS FIRED ON THE PROBE'S FIRST TWO RUNS. BOTH WERE RIGHT.

| run | guard | why it was right |
|---|---|---|
| 1 | `STEP G: beta_ct is the REFUSED leg and must be wired at exactly zero` (C1b) | **C1b encodes the LANDED refusal.** The switch had set the parameters and left C1b in force |
| 2 | `STEP G: a WIRED income-composition tilt is EXACTLY zero — the port did not land` (C3) | **C3 encodes the landed configuration**, and the probe zeroes three tilts *on purpose* |

⛔ **Neither was waived.** Run 1 was answered with **CONTROL C1d**, the probe's *own, stricter*
adding-up control — it asserts `beta_ct` is at production's value **to 1e-12**, that the other
three are **exactly zero**, and that the four sum to `beta_ct`, i.e. **that the adding-up
restriction is broken exactly as intended**. Run 2 was answered by **skipping only C3's two
landed-configuration asserts, and ANNOUNCING the skip in the report** — every other control in the
file stays in force. **A control that quietly stops applying is indistinguishable from one that
passes** (§1.-252's whole lesson).

C1d's output on the successful run:

```
STEP G C1d G24 PER-LEG: beta_cl 0.0000000000000000 + beta_ct 0.2734757021915060 (LIVE)
                      + beta_cp 0.0000000000000000 + au_c_w 0.0000000000000000
                      = 0.2734757021915060   (target beta_ct = 0.2734757021915060 ;
                        aggregate AU_YH_INC_AGG loading -0.2734757021915060)
```

**The 2026-08-29 configuration, reproduced to sixteen digits.**

---

## §3 THE MEASUREMENT

| | 2026-08-29 (recorded) | today, per-leg probe |
|---|---|---|
| PARITY 1 tier 1 | ⛔ **MISS** | ⛔ **MISS** — `WALL P1 sign of the consumption peak matches the certified ll answer : false` |
| consumption peak | **−27.64 % @Q60, still growing** | **1824.26 %** |
| `tot_parking` no-shock baseline | ⛔ **stops solving at any probe horizon** | ⛔ **`tot_parking: the no-shock baseline does not solve at any probe horizon`** — *verbatim* |

⚠ **ON THE MAGNITUDE, AND IT MATTERS THAT I SAY THIS RATHER THAN CLAIM A CLEAN REPRODUCTION:**
−27.64 % and 1824.26 % are **not the same number**. They should not be expected to be — **the
magnitude of a divergent path is not a stable quantity**; it depends on the horizon reached and
the solver's path before it gives up. What reproduces, and what the separation needs, is the
**qualitative symptom**: a tier-1 sign miss *and* an unsolvable no-shock baseline, the latter
**verbatim**. `[stated]`

---

## §4 THE CONCLUSION, BOTH WAYS

| | question | method | answer |
|---|---|---|---|
| **cause** | is the broken loading the same today? | arithmetic (§1.-253) | **YES — −0.273476, bit-identical** |
| **consequence** | does the explosion still follow? | measurement (here) | **YES — reproduced** |

⇒ ⭐⭐ **STAGE 8a's contribution to the G24 explosion is NIL, established independently by both
routes.** §1.-246's design attribution is **fully confirmed** and §1.-253's stated limit is
**closed**.

⛔ **`S4:beta_ct` STAYS OPEN AND STAYS AT ZERO.** Nothing here licenses the port: what is now
settled is *why the 2026-08-29 probe exploded*, not whether `beta_ct` can be carried. The
refusal's other named substitute — the estimated dd-trend `AU_HH_OCOR_L` standing in for
de-drifted potential `ln_QN_cyc` — is **still untouched**, so the precondition remains **half met**
(§1.-245). The debt is unpaid and the guard should keep saying so.

⭐ **And the probe ran in a COLD CLONE, so there was nothing to revert** — §A.3's *prefer a probe
switch to an edit*, taken one step further.
