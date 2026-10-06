# PREREG — S1.2 / G24: THE `beta_ct` RETRY, ON THE STATE AFTER STAGE 8a

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 58bef9e3 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->

**⛔ WRITTEN BEFORE ANY EDIT AND BEFORE ANY RUN.** Predictions are in the units the instruments
actually report. Nothing below is adjusted after seeing a result.

## §1 THE MECHANISM `[stated]`

`beta_ct` is one of four income-composition tilts in `c_hat`. In production the four
(`beta_cl`, `beta_ct`, `beta_cp`, `a_c_w`) sum to **exactly 1** — measured bit-exact by
`consumption.m`'s CONTROL C1a — so they are a pure **composition tilt** and the aggregate loading
on `yh_inc_agg` is exactly **−1**. The twin refuses `beta_ct` (wired at 0), so its wired sum is
`1 − beta_ct = 0.726524` and a **common** move in all four income gaps shifts the twin's target by
`−0.2735 ×` that move where production's shifts it by **0**. That is the disclosed cost.

**Why it was refused (MEASURED 2026-08-29, four per-leg pilot probes, one tilt live at a time):**

| probe | PARITY 1 tier 1 | consumption peak |
|---|---|---|
| `beta_cl` only | PASS | −1.089 % @Q15 |
| `beta_cp` only | PASS | −0.666 % @Q14 |
| `au_c_w` only | PASS | −0.678 % @Q14 |
| **`beta_ct` only** | ⛔ **MISS** | **−27.64 % @Q60 AND STILL GROWING**, and `tot_parking`'s **no-shock baseline stopped solving at any probe horizon** |

`beta_ct` is the only tilt whose state closes a loop through the **fiscal rule**:
`consumption → AU_B_H/AU_B_G → AU_TAU_G_GAP → AU_TR_H_REAL_GAP → consumption`, with a **15.4×**
amplifier from `/au_tau_G_ss = 0.065` in `fiscal.mod [H10]`. Production carries the same loop and
is stable in it.

**Why the retry is licensed now.** `twin_structure_pin.txt` names **two** substitutes on the other
side of `c_hat` as the difference: (i) the collapsed 7-state pv chain standing in for
production's `pv_yh`, and (ii) the estimated dd-trend `AU_HH_OCOR_L` standing in for de-drifted
potential `ln_QN_cyc`. **STAGE 8a (§1.-243) retired (i)** — `AU_PV_YH` is production's own 15-leg
literal, re-derived to 4.90e-13 at every build.

⚠⚠ **(ii) IS UNTOUCHED, SO THE PRECONDITION IS HALF-MET, NOT MET.** I am **not** predicting a
landing. §1.-201 is the precedent that a measured, attributed refusal is a good result.

## §2 THE DESIGN — A PROBE SWITCH, NOT AN EDIT TO THE LANDED CONFIGURATION

⭐ The retry is a **new environment switch `AUSPAC_S7G_RETRY_BETA_CT`**, mirroring the existing
`AUSPAC_S7G_OFF` probe mechanism. With it unset — every ordinary run, every battery, every
commit — `beta_ct` stays **refused at 0** and every existing control keeps its current meaning.

**This is deliberate and it is the §A.3 stopping rule made unnecessary rather than merely
obeyed:** a probe switch has nothing to revert. If the retry fails, the shipped default was never
changed, so there is no window in which a bad configuration exists on disk.

## §3 PREDICTIONS — WITH BANDS, IN THE INSTRUMENTS' OWN UNITS

| # | prediction | band / instrument | ground |
|---|---|---|---|
| **P1** | with the switch **OFF**, everything is bit-unchanged | `run_block_check.sh consumption` 0 aborts; `pval('beta_ct') == 0` | the switch is additive |
| **P2** | with the switch **ON**, the twin's four tilts sum to **exactly 1** | `\|sum − 1\| < 1e-12` (new control C1c) | production's adding-up restriction, C1a |
| **P3** | with the switch **ON**, the aggregate `AU_YH_INC_AGG` loading goes **−0.726524 → −1.000000** | `< 1e-12` | it is `−(sum)` by construction |
| **P4** | ⛔ **KILL CLAUSE.** consumption's monetary peak stays inside **\|peak\| < 5 %** AND its peak quarter is **< Q40** | `parity/monetary_irf_report.txt` | the 2026-08-29 failure was **−27.64 % @Q60**, i.e. **5.5× outside** this band and **20 quarters** beyond it. A band this wide cannot be met by accident |
| **P5** | ⛔ **KILL CLAUSE.** `tot_parking`'s **no-shock baseline solves** | `parity/tot_parking_report.txt` — the baseline solve, *not* the T7 level wall, which is RULED PERMANENT (§1.-103, option A §1.-232) and must **not** be read as this kill | the 2026-08-29 failure stopped solving at any horizon |
| **P6** | **DIRECTIONAL, and it is the whole point of retrying.** If the failure recurs, it is **SMALLER** than −27.64 % | `\|peak\|` vs 27.64 % | retiring the mis-weighted collapse should reduce, not raise, the fiscal loop's gain. ⚠ **If it is LARGER, STAGE 8a made this worse**, which is a materially important finding and must be reported as one, not buried |
| **P7** | PILOT GATE stays ALL PASS with the switch OFF after the edit | `gates/pilot_gate_report.txt` | additive change |

⚠ **P6 IS THE PREDICTION I AM LEAST SURE OF, AND I AM RECORDING THAT.** §1.-243 measured that a
fuller income PV made monetary transmission **deeper**, not shallower (−1.299 → −1.339). The same
logic applied here says a fuller PV could make the fiscal loop **stronger** too. P6 is the
hypothesis the retry exists to test, not a result I expect to confirm.

## §4 THE CONTROL, AND IT MUST BE SHOWN TO FAIL

**C-G24a** — the new C1c assertion re-derives the adding-up target **from the compiled production
model** (`pprod`), never from a typed constant, so it cannot go stale (§A.4: prefer a control that
RE-DERIVES over one that asserts a typed value).

**The demonstration:** with the switch ON, deliberately perturb the wired `beta_ct` by `1e-9` and
confirm **C1c FAILS**; then remove the perturbation. A control that has not been seen to fail
proves nothing (§1.-56).

**C-G24b** — with the switch OFF, `consumption.m`'s existing C1b must still assert
`pval('beta_ct') == 0` and the wired sum must still equal `1 − beta_ct`. If the switch leaks into
the default path, C1b fires. **The existing control guards the new one.**

## §5 WHAT WOULD MAKE THIS A LANDING, AND IT IS NOT THIS SESSION'S CALL TO SHIP

Even if every prediction holds, landing `beta_ct` means changing the shipped configuration, which
needs its own battery, `diff_legs`, a re-freeze that **cannot currently be taken** (§1.-245(1)),
and a coverage/ratchet pass. **This stage measures; it does not ship.** The deliverable is a
number for G24 either way.
