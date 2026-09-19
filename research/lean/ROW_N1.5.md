# ROW N1.5 — the minimal check: unconditional baseline + one permanent supply shock — MEASURED

Opened by the principal, 2026-09-18: *"Just do one unconditional baseline all regimes to check that the LR output gap is zero.
Then do 1 LR shock all regimes raising productivity by 1% permanently and make sure that is sensible."* Battery `L105A` was stopped
~55 min in (no token, nothing scoreable) and replaced by this. Model = the N1.4 consol build.

**Cost: 233 s for both legs in all three regimes**, against `L105A`'s projected 3–5 h. Four runs total, ~35 min including the
diagnostics below. The loop works.

## Instrument (all opt-in, all DOWNGRADE THE REPORT TOKEN so a fast run can never be scored as D0)
- `LR_ARMS` — run one arm in every regime (`lr_probe.m`). ⚠ It must sit **after** the LR4 size patch, which indexes
  `eps_pibar_perm` by name and aborts on a filtered list; first run found that in under a minute.
- `LR_T` — the solved horizon.
- `TWIN_RES_CARRY` — read inside `twin_baseline.m`, so R0, HY **and** `pf_exhibit_setup`'s MCE baseline all pick it up with no
  call-site edits. An explicit `opts.res_carry` still wins.
- `LRBASE` rows — the no-shock path's **own** gaps. Every `LRROW` is a *deviation from* that path, so the instrument had never
  printed the baseline's own long-run state.

## LEG 1 — the unconditional baseline is NOT at zero, and it is MOSTLY add-factors

| baseline @T | R0 `hosts` | MCE `hosts` | HY `hosts` | **R0 `none`** |
|---|---|---|---|---|
| `AU_Y_GAP` | −0.0737 | −0.0812 | −0.0729 | **+0.0327** |
| `AU_YHAT_NM_DEM` | −0.0807 | −0.0869 | −0.0791 | **+0.0413** |
| `AU_U_GAP` | −0.6655 | −1.0817 | −0.6754 | **+0.3338** |
| `AU_H_GAP` | −0.0921 | −0.1017 | −0.0913 | **+0.0409** |
| `AU_S_GAP` | +0.1898 | +0.1300 | +0.0282 | **+0.0344** |

Every gap shrinks **and flips sign** when the residuals stop being carried ⇒ the bulk of the parked baseline is `res_carry='hosts'`,
ECB-MC's operational convention and a principal ruling — **by design, not a defect.** ⚠ But the pure model still does not close:
**+0.33 pp on the u-gap and +0.033 pp on the output gap remain, and the u-gap is still GROWING at Q400** (+0.278 → +0.334).

⛔ **And the forward regimes cannot be set up at all on the pure-model baseline:** `run_lr_probe: ABORTED -- pf_exhibit_setup: the
seed solve for the terminal condition did not converge`. R0 ran fine (14 s). **`res_carry='hosts'` is load-bearing for whether MCE
and HY are solvable**, not merely for their level. Anyone proposing a pure-model forward exercise needs to know that first.

## LEG 2 — productivity +1 %: R0 and HY are right, MCE is not

| wall | target | R0 | HY | MCE |
|---|---|---|---|---|
| `AU_YSTAR_L` | +1.00 | **+1.018** ✅ | **+1.019** ✅ | **+1.034** ✅ |
| `AU_N` | 0.00 | **+0.006** ✅ | **+0.006** ✅ | −0.061 ❌ |
| `real_wage` | +1.00 | **+0.995** ✅ | **+0.995** ✅ | **+0.463** ❌ |
| `AU_YER` | +1.00 | +0.869 ❌ | +0.870 ❌ | +0.887 ❌ |
| `AU_K` | +1.00 | +1.052 ❌ | +1.055 ❌ | +1.099 ❌ |

**The brief's core supply test passes in the backward and hybrid regimes** — potential +1 %, employment unchanged, real wage +1 %.
GDP short of +1 % in all three is the known N1.1 target (the expenditure identity vs production's supply-built form).

## ⛔ THE T = 800 RUN, AND IT REFUTES §1.-462's "NOT A TERMINAL ARTEFACT"

| MCE `real_wage` | @Q200 | @Q400 | @Q800 |
|---|---|---|---|
| solved at T = 400 | +0.1736 | **+0.4634** | — |
| solved at T = 800 | — | **+0.5735** | +0.8409 |

⇒ **THE SAME CALENDAR QUARTER Q400 READS +0.4634 AND +0.5735 DEPENDING ONLY ON WHERE THE SOLVE WAS TRUNCATED.**

§1.-462 argued the residues were not a terminal artefact because `|dev@T/2| > |dev@T|` on every capital row, and concluded *"the
T = 800 re-run is therefore not owed."* **That reasoning was insufficient and the conclusion is withdrawn.** A path can decay
monotonically into the terminal and still be *depressed* by a nearer one, because the terminal condition prices the whole remaining
path. Monotonicity rules out a terminal **blow-up**, not terminal **truncation**.

⇒ **Every MCE deviation measured at T = 400 is a LOWER BOUND on its long-run value, not a measurement of it.** N1.3's quoted decay
rates are contaminated by the same truncation.

**The mode is still real and still slow.** Within the T = 800 run: `(1−0.841)/(1−0.573) = 0.373` per 400 q ⇒ **half-life ≈ 281 q**,
extrapolating to +0.94 @Q1600 and +0.98 @Q3200. So MCE's supply response **does** converge to +1 — far beyond any horizon this
harness runs.

⚠ **My pre-registered prediction was +0.77; measured +0.841.** Right zone, but the extrapolation was built on T = 400 numbers that
were themselves truncated, so the reasoning was partly wrong even where the number was close. Recorded as such.

**R0 is horizon-insensitive** (+0.99482 @Q400 at T = 400, +0.99488 @Q800) — the control passes, and the horizon dependence is
specific to the forward regime.

## What this changes
1. **D0's MCE column cannot be scored at T = 400 as though it were a long-run measurement.** That bears on R67's ±0.05 bar and on
   every MCE row in `lr_pin.txt`.
2. N1.3's re-scoping stands, but its **rates must be re-measured** at a horizon where the terminal does not move the answer.
3. The charter's headline test — permanent supply ⇒ output 1:1 — **passes in R0 and HY** and **holds in the limit in MCE**. Whether
   "in the limit at Q3200" satisfies the brief is a question for the principal, not one I should rule.

---

# ADDENDUM (2026-09-18) — THE PRINCIPAL'S "DECAY THE ADD-FACTORS" INSTRUCTION, AND WHERE THE BASELINE ACTUALLY FAILS

## The instruction works, and it is the only route that does
`TWIN_RES_DECAY` added to `twin_baseline.m` (read there so R0, HY **and** `pf_exhibit_setup`'s MCE baseline all pick it up with no
call-site edit; an explicit `opts.res_decay` still wins; token downgraded in `lr_probe`). ⚠ The default `res_decay = 1.0` is itself a
**principal ruling** (§1.-120, 2026-08-23) and 1.0 means *held forever* — the launch disequilibrium re-imposed every quarter to Q400.

At **0.95** (half-life 13.5 q, ~3e-5 of launch by Q200) **all three regimes solve** (MCE relres 4.1e-15, HY 1.1e-15) — the route
`res_carry='none'` could not take, since its `pf_exhibit_setup` terminal seed does not converge at all. And R0's decayed baseline
reproduces the pure-model one to four decimals (`AU_Y_GAP` +0.032688 vs +0.032674), proving the add-factors are gone by T.

## What closes (R0, decay 0.95)
| | Q200 | Q400 | Q800 |
|---|---|---|---|
| `AU_Y_GAP` | +0.0322 | +0.0327 | +0.0317 | **settled, inside R67's ±0.05** |
| `AU_H_GAP` | +0.0402 | +0.0409 | +0.0397 | settled |
| `AU_S_GAP` | +0.0347 | +0.0344 | +0.0342 | settled |
| **`AU_U_GAP`** | **+0.2688** | **+0.3334** | **+0.4252** | **still moving, 6–8× the bar** |

## It is NOT the NAIRU
```
AU_UBAR_EFF   4.226741   4.226741   ← EXACTLY constant
AU_U          4.560160   4.651894   ← actual unemployment drifts up
```
Falling increments (0.0646 then 0.0459 per 200 q, ratio ≈ 0.79) ⇒ converging, not unbounded, to ≈ **+0.58 pp** over ~2000 q
`[inferred]`, three-point fit.

## ⭐ WHICH GAP DRIFTS — the decomposition that settles the ordering
| sector gap | @Q400 | @Q800 | |
|---|---|---|---|
| `AU_YHAT_NM_DEM` | +0.0413 | +0.0591 | **drifting** |
| `AU_YHAT_DW_GAP` | +0.0390 | +0.0562 | **drifting** |
| `AU_YHAT_NMK_DEM` | −0.0131 | −0.0240 | **drifting** |
| `AU_QM_GAP` | +0.000000 | +0.000000 | flat |
| `AU_IV_GAP` | −0.000002 | −0.000002 | flat |
| `AU_YHAT_AG_GAP` | +0.000000 | +0.000000 | flat |

**Three of the six sector demand gaps drift; three are exactly flat.** Non-mining demand and **dwelling** drift at almost the same
rate (+0.0178 vs +0.0172 per 400 q) and move together; non-market demand drifts the other way.

⭐⭐ **`AU_Y_GAP` is stable ONLY because it is a different object** — the expenditure identity `log(AU_YER) − AU_YSTAR_L`, which does
not see the sector gaps at all. The baseline's internal inconsistency at Q800 is exactly this: output **+0.03 % above** potential,
hours **+0.04 % above** trend, employment **≈0.35 % below** trend — a labour shortfall that no output object objects to.

## ⛔ AND THIS IS WHY N1.1 IS NOT THE FIX, MEASURED RATHER THAN REASONED
I applied N1.1 on this stack to test whether production's supply-built GDP closes the drift. **The result was byte-identical to the
un-applied run on all eight baseline rows** — which is how I found that `apply_N1_1.py` edits the SOURCE (`simulation/identities/*.inc`,
`build_dbase.m`) while the probe compiles the GENERATED `consumption_joint.mod`; without a pilot regeneration the change never
reaches the model. **Identical numbers were the evidence, not a null result.**

But the sector table above answers the question without spending the regeneration: N1.1 makes `AU_Y_GAP` the VA-weighted sum of
**exactly these six gaps**, three of which drift. ⇒ **N1.1 would IMPORT the drift into the output gap, not cure it** — which is
precisely what L99A recorded (§1.-455: *"the sector-gap `AU_Y_GAP` carries the parking integrator `AU_YHAT_NM_DEM` at weight 1,
consumption inherits its drift"*).

⇒ **R68's ordering (N2 and the drift before N1.1) is CONFIRMED, and for a better reason than R68 gave.** Not merely "those LR3 rows
belong to N2", but: **N1.1 replaces a stable object with a drifting sum, so the drift must be cured first.**

⚠ N1.1 was reversed anchor-by-anchor (`apply_N1_1.py` has no `--revert` and it edits `lr_probe.m`, which carries this session's
instrument work). `model.inc` matches its pre-apply snapshot; `consumption_joint.mod` never moved.

## ⇒ NEW ROW N1.6: the unconditional baseline does not close, and the target is the three drifting sector demand gaps
Not the NAIRU, not the output identity, not the GDP form. The dwelling gap drifting in lockstep with the non-mining demand gap is
the first thread.

---

# ROW N1.6 — THE BASELINE DRIFT IS FOUND, MEASURED AND (FOR THE DRIFT) SOLVED. THE LEVEL IS NOT.

Worked candidate by candidate at the principal's instruction, cross-checking production. Eight R0 runs, ~1–2 min each; no battery.

## 1. Which objects drift, and which are passengers
| | own lag? | @Q400 → @Q800 |
|---|---|---|
| `AU_QM_GAP` | `au_rho_qm*(-1)` | 0 → 0 **flat** |
| `AU_YHAT_AG_GAP` | `au_rho_ag*(-1)` | 0 → 0 **flat** |
| `AU_IV_GAP` | a first difference | ~0 **flat** |
| `AU_YHAT_NM_DEM` | **NONE — level minus level** | +0.0413 → +0.0591 |
| `AU_YHAT_NMK_DEM` | **NONE — level minus level** | −0.0131 → −0.0240 |
| `AU_YHAT_DW_GAP` | `au_rho_dw*(-1)` but driven by `AU_YHAT_NM_DEM(-1)` | +0.0390 → +0.0562 — **a passenger** |

**Everything with an own lag is stationary. The two sources are the level-minus-level identities.** Dwelling only drifts because
non-mining demand does.

## 2. The drift IS the growth mismatch — verified to four significant figures
```
AU_Q_NM_DEM_L         growth = 0.328812 %/q
au_w_qn_nm*AU_QN_NM_L growth = 0.583 * 0.556351 = 0.324353 %/q
                    mismatch = 4.459e-05 /q
         MEASURED gap drift  = 4.459e-05 /q      ✓
```

## 3. ⭐ THE STRUCTURAL CAUSE: the de-drifting and re-drifting weights do not match
`AU_Q_NM_DEM_L` de-drifts each component by `AU_G_QNM` and then re-drifts once by `+ AU_G_QNM*au_w_qn_nm/100`:

| | weight |
|---|---|
| c 0.3210 · ib 0.0813 · ih 0.0460 · gc 0.0622 · gi 0.0275 · x 0.1614 · **m −0.2300** | **S = 0.469331** |
| the single re-drifting term `au_w_qn_nm` | **0.583000** |
| | **mismatch −0.113669** |

⇒ `drift ≈ (S − au_w_qn_nm) × (g_components − AU_G_QNM)`. **The identity is stationary only if the components grow at exactly the
de-drifting rate**; any mismatch is amplified by −0.114 and accumulates without bound.

⭐ **Production does not have this exposure.** `au_pac.mod:1610` *defines* `g_qnm = (g_y − w_qn_m*g_qm − (w_qn_nmk+w_qn_dw+w_qn_ag)*g_y)/w_qn_nm`
— "offset so the VA-weighted `dln_y_star` stays EXACTLY `g_y`" — and it de-drifts each component by its **own** `g_j`
(`dln_c − g_c`, `dln_ib − g_ib`, …, `au_pac.mod:3110/3150`). **The twin imported the RATE but not the CONSTRUCTION**, and collapsed
production's component-specific `g_j` into one `AU_G_QNM`.

## 4. SOLVED, for the drift: `AU_G_QNM ≈ 0.509 %/q`
| `AU_G_QNM` | gap drift /q | u-gap drift /q |
|---|---|---|
| unset (effective ≈0.556) | +4.459e-05 | +2.29e-04 |
| 0.556351 | +4.491e-05 | +2.31e-04 |
| **0.5088** | **−4.72e-07** | **−5.1e-06** |
| 0.740525 | +2.227e-04 | +1.14e-03 |
| 0.80 | +2.799e-04 | +1.43e-03 |

At **0.5088** the demand gap is flat (+0.022802 → +0.022330) and **the unemployment gap stops drifting** (+0.238253 → +0.236211),
against +0.425 and climbing to ≈+0.58 before. Refined zero ≈ **0.5093**.

⚠ **An experimental error on the way, recorded:** I first fitted the slope through the *unset* run and a forced-constant run — two
different experiments — got a zero at 0.7405, and it made the drift five times WORSE. Both points must be forced constants.

## 5. ⛔ BUT THE LEVEL DOES NOT CLOSE
At `AU_G_QNM = 0.5088` the u-gap **parks at +0.237 pp** — still ~5× R67's ±0.05 bar. **The drift is removed; the level is not.**
Zeroing the drift is necessary and not sufficient.

## 6. Two candidate fixes, and they are not equivalent
- **(A) STRUCTURAL, preferred:** make the de-drifting and re-drifting weights agree, so `(S − au_w_qn_nm) = 0` and the exposure
  vanishes *identically* — no dependence on what the components happen to grow at. This is production's logic ported properly, and it
  is the fix §1.-220 means by "ALIGNMENT". ⚠ `au_w_qn_nm` also multiplies `AU_QN_NM_L` in the gap definition, so the two roles must be
  separated before either can move.
- **(B) CALIBRATE `AU_G_QNM` to ≈0.509.** Zeroes the drift today, fragile tomorrow: any re-estimation moves `g_components` and the
  drift returns. It is a fitted number, and CLAUDE.md permits calibration only where unidentified, disclosed — this is identified.

⇒ **Recommend (A)**, with (B) available as a stopgap if a battery is needed before (A) can be built.

## 7. What is NOT yet explained
The measured slope `d(drift)/d(AU_G_QNM) = 9.543e-04` against `S/100 = 5.379e-03` from the weights — a **5.64× gap**, because
`AU_G_QNM` also enters `AU_B_F`, `AU_B_G` and `AU_B_H` and feeds back through the sector balances. The closed form above is therefore
a first-order account, not the whole system. `[inferred]` on the decomposition; `[stated]` on every measured number.

---

# ⭐⭐⭐ N1.6 SOLVED — THE TYPED GROWTH CONSTANTS ARE PRODUCTION'S BGP, NOT THE TWIN'S

## The mechanism, end to end
```
AU_K_DW_G = AU_K_DW_G(-1)*(1-δ_h-au_g_y/100) + (diff(log(AU_IH)) - au_g_ih/100)*(δ_h+au_g_y/100)
```
The AR coefficient and the loading sum to 1, so its **fixed point is `growth(AU_IH) − au_g_ih/100`**.

| | |
|---|---|
| `AU_IH` actually grows at | **0.55886 %/q** |
| `au_g_ih` is typed at | **0.75 %/q** (production's `g_y = g_prod + g_pop`) |
| ⇒ fixed point | (0.55886 − 0.75)/100 = **−0.0019114** |
| measured `AU_K_DW_USE` | **−0.001869** ✓ |

`AU_K_DW_USE` then enters `AU_Q_NM_DEM_L = AU_Q_NM_DEM_L(-1) + …` as `au_w_c·AU_K_DW_USE·au_s_crent·(au_m_crent−au_m_cnr)`.
**A non-zero constant added to an accumulation every quarter is a linear drift by construction.**

**Attribution (per quarter), 94 % accounted:**
| source | contribution |
|---|---|
| `AU_K_DW_USE` (dwelling rent) | **+9.835e-05** |
| `AU_X_RES_USE` (resource exports) | −3.560e-05 |
| `AU_X_AG_USE` (ag exports) | −1.763e-05 |
| `AU_IAD` (import adjustment) | +1.967e-06 |
| components' growth deviation | −5.134e-06 |
| **total / measured** | **+4.196e-05 / +4.459e-05** |

⭐ **This is N1.0b, already filed OPEN**, whose description reads *"au_g_x/c/ib/ih/g/m/y = 0.75 (production's g_y) vs the twin's BGP
0.556 %/q: level offsets on trend-ON (**+4e-5/q residual demand-gap drift**)"* — the exact magnitude, predicted before this session.

## THE FIX, measured (`TWIN_G_TYPED`, an M_.params override at both `dynare()` call sites)
| @Q400 → @Q800 | `au_g_* = 0.75` (now) | **per-component `g_j` (production's design)** |
|---|---|---|
| `AU_K_DW_USE` | −0.001869 | **−0.000018** — 100× smaller |
| `AU_YHAT_NM_DEM` | +0.0413 → +0.0591 **rising** | **+0.0287 → +0.0238 falling** |
| `AU_YHAT_DW_GAP` | +0.0390 → +0.0562 **rising** | **+0.0279 → +0.0231 falling** |
| `AU_YHAT_NMK_DEM` | −0.0131 → −0.0240 | **−0.0020 → −0.0038** — 6× smaller |
| **`AU_U_GAP`** | **+0.333 → +0.425, → +0.58** | **−0.0435 → −0.0684** |
| `AU_Y_GAP` | +0.0327 → +0.0317 | +0.0336 → +0.0359 |

**The drifting gaps now DECAY toward zero, and the unemployment gap goes from +0.43-and-climbing to −0.068.** A common
0.556351 gives nearly the same (−0.044 → −0.071); the per-component set is production's design and marginally better, because the
seven components' growths differ by only 0.004 %/q.

## ⚠ What is fixed and what is not
- ✅ The **drift** is eliminated in the demand and dwelling gaps — they now decay.
- ⚠ `AU_U_GAP` is **−0.068 and still easing at −6.2e-5/q** — 3.7× smaller than before and near R67's ±0.05, but not settled.
- ⛔ **Not yet landed.** This was an `M_.params` override for diagnosis. Landing it means changing the values in the block builders,
  and `au_g_*` also feed the PAC growth-neutrality corrections (`kappa_*_gn`) and the PAC targets — so the blast radius is wider than
  the baseline and only a battery will show it. The principled value is `au_g_y` derived from the twin's OWN trend inputs
  (`AU_EFF_L` + `AU_LSUP_L` ⇒ 0.5564), exactly as production derives `g_y = g_prod + g_pop = 0.75` from its own.

## ⛔ CORRECTION to §3 above, recorded rather than edited away
§3 of this row claimed the cause was a mismatch between the de-drifting weight `S = 0.469331` and the re-drifting weight
`au_w_qn_nm = 0.583`, and proposed equalising them as fix (A). **That was wrong.** The re-drifting weight already equals the weight
on potential, so the trend terms cancel *exactly by construction* — that part of the twin is correct. Checking the algebra before
building it showed fix (A) would have made the drift **13× worse and negative** (−5.878e-04 vs +4.459e-05). The weight difference
governs only the *sensitivity* to `AU_G_QNM`, not the drift itself. **The principal said "build A"; A was not built, because it was
wrong.**

---

# ⛔ STEP 2 CORRECTS THE FIX'S RATIONALE: `au_g_* = 0.75` IS NOT WRONG. THE CONSTANT AND THE EXTRAPOLATION ARE FROM DIFFERENT ERAS.

I set out to *derive* `au_g_y` from the twin's own trends rather than use my fitted 0.5564, expecting to confirm that 0.75 was
production's constant carried over unexamined. **The data says otherwise.**

## The twin's own trend history gives 0.75
```
g(AU_EFF_L)  full sample = 0.37099 %/q        production: g_prod = 0.40
g(AU_LSUP_L) full sample = 0.37474 %/q        production: g_pop  = 0.35
                    SUM  = 0.74573 %/q        production: g_y    = 0.75
```
⇒ **`au_g_* = 0.75` is CORRECT for the twin's own full-sample trend data**, to within 0.004 %/q. It was never an unre-derived import.

## But the forward extrapolation uses a RECENT window
| window (quarters) | g(EFF) | g(LSUP) | sum |
|---|---|---|---|
| FULL | 0.37099 | 0.37474 | **0.74573** |
| 120 | 0.31432 | 0.38023 | 0.69455 |
| 80 | 0.15772 | 0.40345 | **0.56117** |
| 60 | 0.14915 | 0.39247 | 0.54162 |
| 40 | 0.14915 | 0.39817 | 0.54731 |
| 8 | 0.14915 | 0.42382 | 0.57297 |

**The simulated `AU_ELS_L` grows at 0.55602 — squarely inside the recent-window range.** `FORECASTING_MODE.md` says trends are
extended "at their own measured historical drift", and that drift is computed on a recent window.

⭐ **And the reason the two eras differ is economic, not numerical: `g(EFF)` collapses from 0.31432 (120 q) to 0.14915 (60 q and
below)** — Australia's labour-productivity slowdown. `g(LSUP)` is stable at ~0.39–0.40 throughout. So the typed constant embeds
**pre-slowdown** productivity growth while the forward path extrapolates **post-slowdown** productivity.

## ⇒ The drift comes from the INCONSISTENCY, not from either number being wrong
`AU_K_DW_G`'s fixed point is `growth(AU_IH) − au_g_ih/100`. It parks away from zero **iff the de-drifting constant and the trend
extrapolation disagree** — which they do, by 0.19 %/q. **Either of two fixes closes it, and they are different economic assumptions:**

- **(A) Set `au_g_* ≈ 0.556`, the recent-window drift** — treats the productivity slowdown as the twin's BGP. This is what my
  `TWIN_G_TYPED` test did, and it works: `AU_U_GAP` +0.425-and-climbing → −0.068, demand and dwelling gaps decay.
- **(B) Extrapolate the trends at the full-sample 0.746** — treats the slowdown as temporary and productivity as reverting.

⚖ **This is a PRINCIPAL question, not mine to rule.** It is a forecast of Australian productivity growth, and CLAUDE.md's coefficient
policy ("impose theory targets, estimate speeds, calibrate only where unidentified — and disclose") does not settle which era is the
balanced growth path. ⚠ Whichever is chosen, **the same rate must be used in both places**, and that consistency is the actual fix.

⭐ Note that (A) is not merely the convenient choice: the twin's potential `AU_QN_NM_L` already grows at 0.55635 on the baseline, so
the *supply side* has already adopted the post-slowdown rate. Under (B) the trend extrapolation, potential and the typed constants
would all have to move together — a much larger change than (A).

---

# N1.0b ATTEMPT 1 — THE FIX WORKS IN R0 AND CANNOT BE DONE AT RUNTIME. REVERTED.

`apply_N1_0b.py` (4 anchors, round-trips byte-exactly) set `au_g_c/g/ib/ih/m/x/y` from **`gder`'s own derived sum** inside
`twin_baseline`'s trend-ON branch — the same `100*(gder.AU_EFF_L + gder.AU_LSUP_L)` that `AU_G_WORLD` takes a few lines below — plus
N1.0's trend-OFF treatment (drivers flat ⇒ the de-drift rate must be zero). `opts.g_align` default TRUE (R69 is a ruling, not an
option); the flag exists only so the A/B below could be measured.

## ✅ It works, in R0 (minimal check, T = 800, decay 0.95)
| | N1.0b OFF (control) | **N1.0b ON** |
|---|---|---|
| `AU_K_DW_USE` | −0.001869 | **+0.000004** — 467× smaller |
| `AU_YHAT_NM_DEM` | +0.0413 → +0.0591 **rising** | **+0.0285 → +0.0231 falling** |
| `AU_YHAT_DW_GAP` | +0.0390 → +0.0562 **rising** | **+0.0277 → +0.0225 falling** |
| `AU_U_GAP` | +0.333 → +0.425, → +0.58 | **−0.0447 → −0.0720** |

Matching the `TWIN_G_TYPED` diagnostic (−0.0435 → −0.0684); the small difference is one derived rate versus per-component `g_j`.

## ⛔ AND IT BREAKS THE FORWARD REGIMES — a flaw in the implementation, not in R69
`run_lr_probe: ABORTED -- pf_exhibit_setup: the seed solve for the terminal condition did not converge`, the same failure mode as
`res_carry='none'`. Cause, read from `pf_exhibit_setup.m`:
```
:80   dynare('consumption_joint', ...)        <- compiles the BACKWARD model
:81   twin_baseline(2*T)                      <- N1.0b sets M_.params HERE
:125  dynare('consumption_joint_mce', ...)    <- RECOMPILES; M_ is REPLACED, the mutation is WIPED
:134  derive PESTAR                           <- runs with au_g_* back at production's 0.75
```
⇒ under MCE/HY the **baseline** is built on the derived BGP (0.556) and handed to a **model** still compiled at 0.75. An inconsistent
pair, and the terminal fixed point has no reason to exist for it. ⭐ **A runtime `M_.params` mutation survives only until the next
`dynare()` call** — the side effect I flagged when building it, and it is fatal here rather than merely untidy.

**REVERTED**, `twin_baseline.m` byte-identical to its pre-N1.0b snapshot (`5ce832d2`), R0 baseline confirmed back to the drifting
control (+0.333 → +0.425, `AU_K_DW_USE` −0.001869).

## ⇒ THE CORRECT DESIGN, which is what step 3 scoped before I took a shortcut
`au_g_*` must be set **at BUILD time, in the compiled source**, not at baseline time:
1. Factor the derived rate into ONE shared function — `100*(g(AU_EFF_L) + g(AU_LSUP_L))` off the dbase, the same computation
   `gder` performs, with `eff_regime` honoured (`effreg = 'rba'` IMPOSES `G_PROD_RBA = 0.175 %/q`, so the twin's BGP is the RBA's
   long-run productivity assumption plus derived labour supply — a deliberate economic choice, not an accident).
2. Call it from the four block builders in place of `pprod('g_*')` (`business_inv.m:204`, `exports.m:41-47`, `fiscal`, `supply`).
3. **Re-base their seam assertions onto it.** Those asserts currently pin `au_g_*` to production's values and are precisely why this
   inconsistency survived; they must assert agreement with the twin's derived rate instead.
4. `twin_baseline`'s `gder` then calls the same function, so build time and baseline time cannot diverge — R69's "derive, never type"
   satisfied by construction rather than by coincidence.

⚠ Cost: the block builders run in the pilot leg (~13 min), so each iteration is slower than the 2-minute R0 check used above.

## N1.0b ATTEMPT 2 — the foundation is IN and verified; the wiring is a build-pipeline change
`dd_twin/blocks/twin_bgp_rate.m` — **the single source of truth for the twin's own BGP rate**, reproducing
`twin_baseline.m:563-572` and `:100` exactly (same `mean(diff(finite(h)))`, same 1994Q1 slice, same `G_PROD_RBA` literal):
```
g_EFF  = 0.175000 %/q   IMPOSED (RBA 0.7 %/yr, eff_regime 'rba' -- the DEFAULT)
g_LSUP = 0.377618 %/q   derived
g_bgp  = 0.552618 %/q   <- the twin's own BGP   (simulated AU_ELS_L growth 0.556020, gap 0.003)
         0.732397 %/q   <- what eff_regime='derived' would give, i.e. production's 0.75
```
⭐ **So the whole 0.75 → 0.556 discrepancy IS the RBA productivity imposition.** The twin deliberately projects on the RBA's
long-run assumption; `au_g_*` were left on production's. R69 is better grounded than when it was ruled.

### ⚠ Why the wiring is not a block-builder edit after all
Tracing the chain: `build_joint.m` (27 lines) calls Dynare's `aggregate()`, which assembles `consumption_joint.mod` from
`dd_twin/simulation/estimation/<block>/parameter-values.inc`. **`au_g_y` is written into TWO of them** (`fiscal` and `supply`), and
no block builder names those files — they are emitted by the mint machinery. So the setters are in three different places:

| constant | set by |
|---|---|
| `au_g_ib` | `business_inv.m:204` `set_param_value(..., pprod('g_ib'))` + assert `:205` |
| `au_g_x, au_g_c, au_g_ib, au_g_ih, au_g_g` | `exports.m:41-49` struct from `pprod('g_*')` |
| `au_g_g` | `fiscal.m:701` `port_g` struct |
| `au_g_m` | `imports.m:104` |
| **`au_g_y`** | **no builder — a literal in two `parameter-values.inc`, emitted by the mint** |

⇒ the remaining work is: point every one of those at `twin_bgp_rate()`, re-base the seam asserts (which currently pin them to
production and are why this survived), and find the mint path that emits `au_g_y`. Each iteration costs a pilot regeneration
(~13 min) plus the minimal check (~4 min).

⛔ **NOT attempted in this session.** The foundation is committed and verified; the wiring touches the generated-source pipeline in
three different mechanisms and would leave the tree half-modified if interrupted.

## N1.0b ATTEMPT 3 (WIRING) — REVERTED. THE SCOPE IS 12+ SEAM SITES, NOT 7, AND `aggregate()` SAID SO.
`apply_N1_0b_wire.py` pointed 8 anchors across 5 builders at `twin_bgp_rate()`, round-tripping byte-exactly, lint clean, and the
derived rate DID land (`STEP L1 business_inv: au_g_ib 0.5526 %/q`). The pilot then aborted at step 7:
```
Error using aggregate: More than one assigment for parameter au_g_ih with different values
(see cherrypicked files in .../estimation/fiscal and .../estimation/exports)
```
⭐ **A correct guard.** `aggregate()` refuses a parameter assigned by two blocks with different values — the "cannot silently
diverge" property `financial.mod:267` describes. It caught that `fiscal` also assigns `au_g_ih`, from a site I had not mapped.

### The true scope, enumerated afterwards
| block | assigns |
|---|---|
| `exports` | `au_g_x, au_g_c, au_g_ib, au_g_ih, au_g_g` |
| `supply` | **all seven** |
| `fiscal` | `au_g_y, au_g_g, au_g_ib, au_g_ih, au_g_c` |
| `business_inv` / `imports` | `au_g_ib` / `au_g_m` |

and the ports are **bulk loops over name lists**, not direct calls — `supply.m:83` (`m5names`, 50+ parameters), `fiscal.m:36-37`,
`fiscal.m:241`, `fiscal.m:719`, `mining.m:30` — each closing with a **worst-diff faithfulness assert** that the twin landed
production's value. My 7-site map missed them because the names sit inside cell arrays.

⇒ **R69(A) is not a parameter change. It is a structural change to the twin's production-seam layer**: carving per-name exceptions
into ~12 bulk ports and re-basing each one's faithfulness assert. That is fighting the design at every site.

### ⛔ AND IT DAMAGED UNTRACKED STATE — the lesson worth keeping
`.gitignore:309` ignores `dd_twin/**/*.mat`, so **`dbase_updated.mat` is not in git**. The aborted pilot rewrote it with the wiring
half-applied; `git checkout` restored every tracked file and could not touch it, and **Check H and Check U failed on the
inconsistency**. Recovered by re-running the pilot on the reverted tree (PILOT GATE: ALL PASS). ⚠ **Running a build with a
half-mapped change can corrupt state git cannot restore** — the same class CLAUDE.md names for the production `.mat` files.

### Final state
Tree restored to HEAD; guard sweep back to the session baseline — Check Z 55 and Check Q 30/3/0 (both pre-existing disclosures),
**H / O / MF / U / W all PASS**. One fix kept: `twin_bgp_rate.m`'s docstring tripped Check U's S2 (`'rba' (default) | 'derived'`
read as declaring `derived` against a live `rba`); reworded, U back to PASS. `twin_bgp_rate.m` itself stays — it is verified and it
is the foundation either option needs.

### ⚖ FOR THE PRINCIPAL: the implementation costs make the original fork worth re-reading
| | economics | implementation |
|---|---|---|
| **(A)** `au_g_* → 0.556` | the slowdown IS the BGP; potential already grows at 0.5564 | **~12 seam exceptions**, each weakening a faithfulness assert |
| **(B)** extrapolate at 0.746 | productivity reverts to its full-sample drift; matches production AND the typed constants | **`eff_regime` `'rba'` → `'derived'`** in `twin_baseline` — one line, yielding a derived rate of 0.7324 %/q (the live compiled `au_g_y` is 0.75 and would be left alone) |

⚠ (B) is not free: it moves potential's growth too, so the whole supply side shifts, and it overrides a deliberate RBA assumption.
But it is one place against twelve, and it does not fight the "port from production, assert equality" invariant the twin is built on.

## ⛔ OPTION (B) BUILT, MEASURED, REVERTED — it does not work, and it is worse than (A)
Principal ruled (B) on my "one line vs twelve" framing. `apply_N1_0b_B.py` (4 anchors, byte-exact round-trip) flipped
`twin_baseline`'s `effreg` default `'rba'` → `'full'`. Measured, R0, T = 800, decay 0.95:

| @Q400 → @Q800 | control | **(A) `au_g_*`→0.556** | **(B) `effreg 'full'`** |
|---|---|---|---|
| `AU_K_DW_USE` | −0.001869 | **+0.000004** | −0.000568 |
| `AU_U_GAP` | +0.333 → +0.425 | **−0.045 → −0.072** | +0.084 → +0.124 |
| `AU_YHAT_NM_DEM` | +0.041 → +0.059 ↑ | **+0.029 → +0.023 ↓** | +0.035 → +0.043 ↑ |
| `AU_Y_GAP` | +0.033 → +0.032 settled | +0.034 → +0.036 settled | ⚠ **+0.072 → +0.114 DRIFTING** |
| `AU_H_GAP` | +0.041 → +0.040 settled | +0.042 → +0.045 settled | ⚠ **+0.090 → +0.142 DRIFTING** |

**Two failures.** (i) It closes only ¾ of the gap: the projection reaches **0.68684 %/q**, not the 0.7324 `twin_bgp_rate` predicts,
because `AU_ELS_L` carries the `UBAR` term and the NSUP bgp-mode interaction — so the mismatch against the typed 0.75 goes
−0.194 → −0.063 and keeps drifting. (ii) ⚠ **It destabilises `AU_Y_GAP` and `AU_H_GAP`, which were settled inside R67's ±0.05**;
the output gap reaches +0.114, over twice the bar. A regression the control did not have.

⭐ **Why (B) cannot work structurally.** (A) sets the constant FROM the projection's own rate, so the mismatch is zero **by
construction**. (B) moves the projection toward the constant — but the projection's realised growth is not a free parameter, it
emerges from the trend chain, so **no `eff_regime` lands it on 0.75 exactly**. (B) can only ever approximate, and the faster trend
disturbs gaps that were fine. ⛔ My "one line vs twelve" framing was right about cost and wrong about whether it solves the problem;
I should have flagged that (B) closes the gap by coincidence of magnitudes rather than by construction.

⇒ **(A) is the structurally correct fix.** Ruled by the principal 2026-09-19 (*"ok do full (A)"*), handed to a new session:
**`research/n10b_optionA_2026-09-19/prompt.md`** — the complete site list (12+, the bulk loops included), the traps, the
minimal-check targets to reproduce, and the exit.
