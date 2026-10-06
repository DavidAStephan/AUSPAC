# FINDINGS — M6 STAGE 7 STEP G: THE `c_hat` LIVE-TARGET WIRING

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: endo 275 (aux 63) / exo 100 / param 636 | mod_sha1 6c6ad151a220 | repo-head: f1c94ba3 + dirty | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

Pre-registration: `PREREG_M6_S7G_CHAT_LIVE_TARGET.md` (with two addenda written **before** the
measurements they govern). Production `dynare/` READ-ONLY and untouched throughout.

---

## §1 THE RESULT IN ONE TABLE

| | S7H5 (committed) | **S7G6 (landed)** | |
|---|---|---|---|
| `pilot_gate` | ALL PASS | **ALL PASS** | ✅ |
| `monetary_irf` TIER 1 | PASS | **PASS** | ✅ |
| Check B | 100.0 / 99.9 / 33-33 / 0 | **100.0 / 99.9 / 33-33 / 0** | ✅ bit-unchanged |
| COVERAGE | 94/377 | **94/377** | as predicted (**P4**) |
| dims | 275/100/632 | **275/100/636** | +4 params |
| `TOTALGAP` | 99 | ⛔ **100** (DEFECT 35→37, UNPORTED 65→63) | ⚠ worse |
| `INSIDE` | 12 | ⛔ **11** | ⚠ worse |
| `shock_battery` TIER 1 MISS | 12 legs | ⛔ **14 legs** (phase 62→64) | ⚠ worse |
| Check X OPEN | 1 | ⛔ **2** (`beta_ct` added, seeded OPEN) | by design |
| legs changed | — | 115 of 136, 11 sign flips | |

**Landed:** three of production's four `c_hat` income-composition tilts, at production's exact
values — `beta_cl` on `wt_H_real_gap`, `beta_cp` on `prop_H_real_gap`, `a_c_w` (twin `au_c_w`) on
`wealth_gap`, each net of `yh_inc_agg`, all at `(-1)`, LIVE target only.
**Refused on a measurement:** `beta_ct`, the transfer tilt. **Also landed:** eight 100× factors
removed from `fiscal`, an independent correctness fix.

⚠ **`TOTALGAP` and `INSIDE` both moved the wrong way.** Under **G19**, whose standing default is
**DISCLOSE**, and **G7**, which forbids re-pinning in either direction, they are disclosed and left
failing. ⭐ **G19 has now been exercised for the first time since STEP C — the principal's ruling is
live work, not a hypothetical.**

---

## §2 ⭐⭐⭐ THE STEP'S REAL CONTENT: A FAITHFUL PORT OF PRODUCTION'S OWN COEFFICIENT BROKE THREE TIER-1 WALLS

Wired production-verbatim, STEP G broke `monetary_irf`'s **P8** (inflation sign), **P12**
(employment falls) and **P17** (unemployment rises), moved **every** IRF peak to Q19x, and flipped
**44 of 136** legs. It took **five batteries and five pilot probes** to attribute, and the
attribution is the finding.

### 2.1 The dead end that had to be measured, not reasoned away

The first diagnosis was a **100× unit error**, and it was real — see §3 — but it was **not the
cause**. Fixing two live factors (S7G3) changed the token block by nothing but `mod_sha1`; fixing
all eight (S7G5) did the same. ⭐ **The pre-registration's original kill clause would have
discarded a correct finding on a mis-specified test**; it was amended (§A6) *before* the result,
after counting readers in the joint model rather than trusting a sink claim.

### 2.2 The attribution — one tilt at a time, and it is unambiguous

A documented switch (`AUSPAC_S7G_OFF`, in `consumption.m`) zeroes any subset of the four. Four
pilot probes, one tilt live each:

| tilt live | net loading | PARITY 1 | consumption peak |
|---|---|---|---|
| `beta_cl` (wage income) | −0.244553 | ✅ **TIER 1 PASS** | −1.089 % @Q15 |
| `beta_cp` (property) | −0.017967 | ✅ **TIER 1 PASS** | −0.666 % @Q14 |
| `au_c_w` (wealth) | +0.119332 | ✅ **TIER 1 PASS** | −0.678 % @Q14 |
| **`beta_ct`** (transfers) | +0.143188 | ⛔ **TIER 1 MISS** | **−27.64 % @Q60, still growing** — and `tot_parking`'s **no-shock baseline stops solving at any probe horizon** |

**Mechanism.** `beta_ct` is the only tilt whose state closes a loop through the **fiscal rule**:
`consumption → AU_B_H/AU_B_G → AU_TAU_G_GAP → AU_TR_H_REAL_GAP → consumption`, with a **15.4×
amplifier** from the `/au_tau_G_ss = 0.065` in `fiscal.mod` [H10]. Production carries the same loop
and is stable in it. The twin is not, and the difference is the twin's **substitutes on the other
side of `c_hat`** — the collapsed 7-state pv chain standing in for `pv_yh`, and the estimated
dd-trend `AU_HH_OCOR_L` standing in for de-drifted potential `ln_QN_cyc`.

⭐ **STEP E predicted this row would be the one that bites** — its own pin note calls `tr_H_fisc`
*"THE ROW THAT MAKES THE WHOLE BLOCK LIVE LATER … its tau_G leg is what makes fiscal consolidation
reach household income."* It did.

### 2.3 ⚖ THE REFUSAL, AND WHY IT IS NOT A TUNING

`beta_ct` is **wired at zero**, not retuned. Retuning it to whatever the walls tolerate is tuning to
a scoreboard (ruled against at P67D) and G5 forbids re-estimation. Written **OUT** at zero per trap
11, so the equation keeps production's shape and the refusal is visible in the `.mod`.

⛔ **THE COST IS DISCLOSED AND ASSERTED, NOT DESCRIBED.** Production's four propensities sum to
**exactly 1.0** — an adding-up restriction making the block a **pure composition tilt**. With
`beta_ct` refused, the twin's aggregate loading on `AU_YH_INC_AGG` is **−0.726524**, so a *common*
move in all four income gaps shifts the twin's target by **−0.2735 × that move** where production's
shifts it by **exactly 0**. `consumption.m`'s control **C1b** asserts that number.

⚖ **RAISED AS G24.** This is the first row in the programme refused because the **twin's
surrounding structure** cannot carry production's own coefficient — not because a state is missing
and not because a ruling is closed. `twin_structure_pin.txt` carries it **OPEN**, deliberately: it
is an unpaid debt, and silencing it EXPECTED would be P33 K6's forbidden move.

---

## §3 ⛔⛔⛔ THE SECOND FINDING — EIGHT 100× FACTORS, FROM ONE REFUTED INFERENCE

`fiscal.mod:382` argued, tagged `[stated]`: *"production `yhat_dom` and the twin's `AU_YHAT_DOM`
share the coefficient and differ by /100 on the regressor, **so production's `ln_*_level` is
100*log and its `dln_*` are %/q**."* ⛔ **The measurement is right; the inference is backwards.**
Production settles it in its own declaration comment, `au_pac.mod:71`:

> `dln_c   // Consumption growth: de-drifted Delta ln_c_level plus the %/q drift g_y; live uses take (dln_c - g_c) into yhat_dom, import IAD, ln_Q_E.`

with `dln_c = (ln_c_level − ln_c_level(-1)) + g_y` (`:2353`) and `g_c = g_y = 0.75`. ⇒
**`(dln_c − g_c) = Δln_c_level` exactly** — the drift production adds is the drift it subtracts, so
**only the constant is %/q** and `ln_*_level` are plain logs. The twin needs `/100` because it
substitutes `diff(log(X))` and must scale its own `g` **constant** down to meet it.

Corroborated four ways: production's own comment; `ln_c_level`/`ln_ih_level` hosts adding
FRACTION `yhat_au` terms; `c_hat`'s income base being a log level at `a_c_y = 1`; and the weights —
`kappa_ph = 1` on the fraction-class `ph_gap` beside `kappa_ihq = 0.1` on `ln_ih_level`, and
`c_share_sav = 0.826` on `ln_c_level` beside `w_sav_L = 0.896` on the fraction `wt_H_real_gap`.

**Eight factors removed**: `AU_S_H_GAP`, `AU_WEALTH_GAP` (live via STEP G), `AU_B_G` ×2,
`AU_B_H` ×2, `AU_B_F`, `AU_MAPU_HAT`.
⛔ **The `AU_PCOM_L` ×100 bridges are a DIFFERENT case and stay** — `pcom_level` really is percent
and production divides it by 100 itself (`:3385`). One bridge wrong, one right, in the same file.

⚖ **G21 IS WITHDRAWN, NOT DEFERRED.** It raised `b_H`'s `w_c*(yhat_au − (dln_c − g_c))` as a 100×
seam **inside production**. There is none — both legs are fraction. The seam was the **twin's**,
introduced by this same inference. ⭐ **G21 was raised off an inference, not a measurement; a gate
row is not evidence.**

⚠ **Measured, and it matters:** removing all eight was **IRF-neutral** (S7G3 ≡ S7G5 ≡ S7G2 at token
level). It is a correctness fix, not a performance one, and it is reported as such.

---

## §4 GUARD EVENTS — four, and each cost something

1. ⛔⛔⛔ **A `.mod` FIX WITHOUT ITS `.m` REPLICATION COST A WHOLE BATTERY.** S7G4 died at
   `WALL 1 replication worst = 6.742e-04 on AU_U_GAP` (wall 1e-6) because six factors were removed
   from `fiscal.mod` and left in `fiscal.m`'s MATLAB replication. ⭐ The two files are **two
   encodings of one equation set**; WALL 1 exists to compare them and did its job, twenty minutes
   late. ⇒ **CONTROL E1b** now greps **both** files inside the block, in one minute.
2. ⛔⛔⛔ **RULE 2 CAUGHT ME READING A STALE ARTEFACT AS A PROBE RESULT.** The first negative-control
   run aborted on an undefined variable *after* the block had rewritten its artefacts; the
   `pilot_gate` and `monetary_irf` reports still read `ALL PASS` and returned numbers **bit-identical
   to the previous run** — which is what made them look real. The mtime check caught it. ⭐ **A
   control that cannot survive its own probe is not a control**: the fix moved the control's
   computation outside the probe guard.
3. ⛔⛔ **MY OWN "SIX SINKS" CLAIM WAS FALSE, AND I FOUND IT BY COUNTING READERS.** `AU_B_G` has four
   readers and reaches the live `c_hat` — *because STEP G opened the path*. ⭐ **Trap 25, one turn
   further on: the reader graph must be re-measured after every step that ADDS a reader.**
4. ⛔ **CHECK C's STATED LIMIT, REALISED** — see §5.

---

## §5 ⛔⛔ A THIRD FINDING, PRE-REGISTERED AND NOT EXECUTED: `ln_c_level`'s `PORT` LINE IS FALSE

`coverage_map_pin.txt` adjudicates `ln_c_level | AU_HH_COR | PORT`. Production's host carries three
**live** legs the twin's does not, whose states all landed at STEP F:

| leg | coefficient | twin state | readers in the joint model |
|---|---|---|---|
| `alpha_DSR*((DSR_gap − DSR_gap(-1))/100)` | **−0.1006** | `AU_DSR_GAP` | ⛔ **0** |
| `alpha_dep*((dep_inc_gap − dep_inc_gap(-1))/100)` | **+0.05** | `AU_DEP_INC_GAP` | ⛔ **0** |
| `alpha_c_wb*(w_sav_T/w_sav_L)*diff(tr_H_real_gap(-1))` | 0.18 × 0.171875 | `AU_TR_H_REAL_GAP` | — |

⭐ Two live states with real production coefficients, **read by nothing** — Check J's class one
level up, in a place neither Check J nor the twin's Check F looks: a **live host leg**. The register
argues the opposite in its own `b2_c` adjudication (*"the cash-flow channel remains explicit in
`alpha_DSR`/`alpha_dep`"*), so the twin has **no consumption cash-flow channel at all**.

⛔ **NOT DEMOTED, and not fixed.** Demoting to `PARTIAL` drops COVERAGE 94 → 93 and breaks Check C's
monotone ratchet, which **G7** forbids re-pinning. The constructive fix is pre-registered as
**STEP G2** (`PREREG_M6_S7G2_HOST_CASHFLOW.md`) and **was not executed** — STEP G's own wall break
consumed the session's batteries. ⚖ **For the principal: land G2 or rule the demotion. This line
must not stay unexamined a third session.**

---

## §6 PREDICTIONS SCORED

| # | outcome |
|---|---|
| **P1** cycle does not bind | ✅ **HELD.** The block compiled, minted and cherrypicked with **no dbase history** for the six states. ⇒ **G22 ANSWERED BY MEASUREMENT: no second `consumption` pass.** `consumption.m` loads the COLD `dbase.mat` where every other block loads `dbase_updated.mat`, so it is structurally cold and rule 17's hazard cannot bite it. |
| **P2** Check B unchanged | ✅ **HELD**, bit-identical, every battery. |
| **P3** `TOTALGAP` moves | ✅ held — 115 of 136 legs, and the ratchet moved the **wrong way**. |
| **P4** COVERAGE does not rise | ✅ **HELD.** 94 → 94. `c_hat` stays `PARTIAL`, now for **two** named reasons instead of one. |
| **P5** propensities sum to 1 | ✅ **HELD**, `1 − sum = 0.0` bit-exact. **The driver said −0.9800; it is −1.0.** |
| **R1** original kill | ⚠ **AMENDED BEFORE THE RESULT** (§A6) — it was mis-specified. |
| **R1″** the real kill | ⛔ **FIRED.** The 100× repair did not restore the walls ⇒ the unit finding is right but is **not** the cause. Recorded rather than defended. |
| **R5** six sinks move nothing | ⛔ **WITHDRAWN before measurement** — `AU_B_G` refutes it. |

---

## §7 ⚖ FOR THE PRINCIPAL — four items

1. ⭐ **G19 IS NOW LIVE.** `TOTALGAP` 99 → 100 and `INSIDE` 12 → 11. I took the standing default
   (**DISCLOSE**) under stop-list rule 3 and re-pinned nothing. If the ruling is **BIND**, STEP G
   should be reverted — `AUSPAC_S7G_OFF=all` reproduces the pre-STEP-G behaviour exactly and the
   revert is one line.
2. ⭐ **G24 — the refusal of `beta_ct`.** Landing three of four is my call under stop-list rule 3;
   whether a *partial* composition tilt is preferable to *none* is yours. The alternative is to
   revert all four and wait for STAGE 8a to replace the pv chain.
3. ⭐ **G22 IS ANSWERED** and needs no ruling: no second `consumption` pass. **G21 IS WITHDRAWN.**
   **G23 IS NEW** (the one-lag seam in the live target — production lags every `c_hat` regressor,
   the twin's pre-existing gap legs do not).
4. ⭐ **STEP G2 is pre-registered and unexecuted** — §5.
