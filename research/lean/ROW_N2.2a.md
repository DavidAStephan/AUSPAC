# ROW N2.2a — THE SLOW FORWARD-REGIME MODE, ATTRIBUTED. Measure only.
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 8b761e73 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-19
     ⚠ THAT STAMP IS PRODUCTION'S (dynare/au_pac.mod, REGIME=0) — the form CLAUDE.md's investigation
     protocol item 5 asks for. THIS DOCUMENT'S CLAIMS ARE AGAINST THE dd-form TWIN:
     dd_twin/model/consumption_joint.mod 8a0a94e621fc. Both are recorded so neither is mistaken for the other. -->

<!-- workflow §3 Phase N2 row N2.2a. ⛔ MEASURE, NO BATTERY, NO MODEL CHANGE.
     Exit: "one register entry naming the loop and the ratio each switch moves; N2.2b's candidate list ORDERED
     by that measurement." Kill: "a candidate proposed without the measurement."
     ⚠ Measured on the N2.1-APPLIED tree (consumption_joint.mod 8a0a94e621fc). N2.1 is IN-PROGRESS, not landed;
     if it reverts, this measurement must be re-taken. Disclosed, not assumed away. -->

## 1. What is being attributed

§1.-462 measured a forward-regime mode with a ~281-quarter half-life (Q400/Q200: `eps_tp` 0.36–0.51, `eps_c`
0.65–0.73, **`eps_s` 0.86–0.87**). R70 ruled that **a slow mode is a defect to shorten, never a horizon to extend**,
and gave the defect to this row. N2.2b may not propose a fix until this row names the loop.

## 2. The instrument — four channel switches, each a single parameter

⭐ All four candidates the workflow names turn out to be **pure parameter switches**, so this row needs no `.mod`
edit and no recompile — they are set post-compile on `M_.params`, the idiom `lr_probe`'s `TWIN_G_TYPED` already uses:

| # | channel | parameter | switch | site |
|---|---|---|---|---|
| 1 | user cost → the investment target | `sigma_nm_w` | −0.2169 → **0** | `AU_IB_NM_TARGET`, `:2161` |
| 2 | capital in potential | `au_ces_alpha` | 0.35 → **0** | `AU_QN_NM_L`'s CES, `:2797` |
| 3 | the Taylor rule's u-gap leg | `au_taylor_u_r` | −0.0273 → **0** | `AU_I_GAP`, `:2044` |
| 4 | Okun | `au_phi_lfp` | 0.5 → **0** | `AU_U_GAP`, `:2779` |

At `au_ces_alpha = 0` the CES term becomes `log(1 − 0 + 0·exp(·)) = log(1) = 0`, so the `AU_KB_NM → potential` edge
is cut **exactly**, not approximately.

⚠ **Each switch gets its OWN no-shock reference, re-solved after the parameter moves.** A switch shifts the
baseline (α = 0 moves potential's *level*), so measuring an arm against the unswitched baseline would report a level
shift as a shock response. Every number is arm-minus-its-own-baseline.

## 3. ⚠ A naming ambiguity in the workflow, resolved by its own parenthetical

N2.2b's acceptance reads *"Q100/Q200 ratio ≤ 0.5 (half-life ≤ 100 q)"*. Read literally, `|x(100)|/|x(200)| ≤ 0.5`
would require the path to **grow**. The parenthetical fixes the intent: the object must at least **halve** between
Q100 and Q200. So this row defines

> **DECAY RATIO := |x(200)| / |x(100)|**, target **≤ 0.5**

which is also the orientation §1.-462 used (it quoted Q400/Q200 = 0.86–0.87, later-over-earlier). Recorded rather
than silently adopted.

## 4. PREDICTIONS, fixed before the switches run

- **P1 — the ordering survives the horizon change.** At T = 200 the decay ratios keep §1.-462's ordering:
  `eps_s` slowest, `eps_c` middle, `eps_tp` fastest.
- **P2 — the slow objects are the CAPITAL ones**: `AU_K` and `AU_KB_NM` carry the highest ratios, above the
  gap and rate objects.
- **P3 — candidate (2), capital in potential, moves the ratio MOST.** Ground: the slow objects *are* the capital
  stock, and (2) is the only switch that cuts a loop running **through** it —
  `AU_KB_NM → AU_QN_NM_L → gaps → investment → AU_KB_NM`. (1) drives investment off the rate but does not close a
  loop through the stock; (3) and (4) are the policy and labour sides.
- **P4 — (3) and (4) move it least**, and if either moves it materially that is itself the finding.

## 5. Kill clause

The row's own: **a candidate may not be proposed without the measurement.** If a switch refuses to solve, it is
reported REFUSED and named as unmeasured — never inferred from the other three.

## 6. What this row cannot do

- It cannot fix anything. N2.2b owns the fix, and only in ECB-MC / FR-BDF form with a source cited.
- A switch is a **counterfactual, not a proposal**: `au_ces_alpha = 0` removes capital from potential, which no one
  is suggesting. It isolates the loop; it does not recommend cutting it.
- It measures MCE only. HY's mode is not attributed here.

---

# ADJUDICATION — 2026-09-19 (baseline + four channel switches, T = 200, MCE)

**The row's exit is met: the loop is named and N2.2b's candidate list is ORDERED BY MEASUREMENT.** ⚠ Two of my four
predictions were wrong, and one gap in my own instrument leaves a question open that I am *not* answering by
inference.

All five no-shock references converged (relres ≤ 1.5e-15). Rows below are only those whose BASE `|x(100)|` exceeds
the 0.01 LR3 floor — below it a ratio is noise.

## The measurement (decay ratio `|x(200)|/|x(100)|`, lower = faster)

| arm | object | BASE | no user cost | K out of potential | no Taylor u-gap | no Okun lfp |
|---|---|---|---|---|---|---|
| `eps_s` | `AU_KB_NM` | **1.053** | 0.461 | 0.498 | **0.008** | ⛔ **26.447** |
| `eps_c` | `AU_M` | 0.686 | 0.601 | 0.767 | 0.352 | 0.762 |
| `eps_c` | `AU_HH_COR` | 0.601 | 0.527 | 0.591 | ⛔ 2.383 | 0.700 |
| `eps_c` | `AU_K` | 0.598 | 0.498 | 0.454 | **0.131** | 0.710 |
| `eps_c` | `AU_KB_NM` | 0.588 | 0.480 | 0.441 | **0.090** | 0.703 |
| `eps_s` | `AU_M` | 0.566 | 0.463 | 0.334 | **0.005** | 0.729 |
| `eps_tp` | `AU_NFA_GDP` | 0.371 | 0.251 | ⛔ 4.696 | ⛔ 1.527 | 0.418 |
| `eps_tp` | `AU_HH_COR` | 0.327 | 0.212 | 0.720 | **0.017** | 0.390 |
| `eps_tp` | `AU_KB_NM` | 0.280 | 0.150 | 0.153 | 0.053 | 0.342 |
| `eps_c` | `AU_NFA_GDP` | 0.124 | 0.437 | ⛔ 1.890 | 0.182 | 0.025 |

## ⭐ THE LOOP, NAMED

**The Taylor rule's unemployment-gap leg is the dominant channel for the capital objects, and it is two-sided.**
Cutting `au_taylor_u_r` collapses `eps_s`/`AU_KB_NM` from **1.053 → 0.008** and `eps_s`/`AU_M` from 0.566 → 0.005 —
but it *destabilises* consumption on `eps_c` (0.601 → **2.383**), the FX gap on `eps_tp` (0.131 → **2.011**) and NFA
(0.371 → 1.527). The loop is therefore
`u_gap → policy rate → user cost / demand → capital → potential → u_gap`, and the policy leg is what keeps it slow.

**⛔ Okun is STABILISING, not the defect.** Cutting `au_phi_lfp` makes `eps_s`/`AU_KB_NM` **26.447** — an order of
magnitude worse than BASE — and worsens 9 of 10 other rows. **Candidate (4) is ruled OUT as a fix and recorded as a
channel that must not be weakened.**

## N2.2b's CANDIDATE LIST, ORDERED BY THIS MEASUREMENT (the row's exit)

1. **`sigma_nm_w` — the user cost into the investment target.** The only switch that improves broadly *without*
   blowing anything up: better on 11 of 14 rows, worst side-effect `eps_c`/`AU_NFA_GDP` 0.124 → 0.437. **Safest
   lever, and it is also N2.2b's own first-named candidate class.**
2. **`au_taylor_u_r` — the Taylor u-gap leg.** Most powerful on capital by far, but it trades capital speed for
   consumption, FX and NFA persistence. Only viable with an explicit disclosure of that trade.
3. **`au_ces_alpha` — capital in potential.** Mixed: helps capital, wrecks NFA on two arms (`eps_tp` 0.371 → 4.696).
4. ⛔ **`au_phi_lfp` — RULED OUT.** Stabilising.

## Predictions vs measured

| # | prediction | outcome |
|---|---|---|
| P1 | the `eps_s` > `eps_c` > `eps_tp` ordering survives | **not cleanly testable** — after N2.1 most `eps_s` objects are sub-tolerance; only `AU_KB_NM` survives the floor there |
| P2 | the slow objects are the CAPITAL ones | ⛔ **NOT MET** — the one growing *wall* object above the floor is the **real wage on `eps_c`** (baseline ratio 1.40); `AU_K` is sub-tolerance on `eps_s` because N2.1 healed it |
| P3 | candidate (2), capital in potential, moves it MOST | ⛔ **WRONG** — candidate **(3)**, the Taylor u-gap leg, does |
| P4 | (3) and (4) move it LEAST | ⛔ **WRONG** — both move it most, in opposite directions |

## ⛔ WHAT THIS ROW DID NOT ANSWER, AND WHY — my own instrument gap

The baseline established that the growing *wall* object at T = 200 is the **real wage on `eps_c` in MCE**
(−0.056 → −0.079, ratio 1.40). **The switch probe does not measure it.** Its object list is
`AU_K, AU_KB_NM, AU_HH_COR, AU_M, AU_NFA_GDP, AU_Y_GAP, AU_YHAT_NM_DEM, AU_U_GAP, AU_S_GAP, AU_RKB_GAP` — no
`AU_RW_L`, no `AU_W`, no `real_wage`. I wrote the probe **before** the baseline told me where to look and did not
update the list.

⇒ **Whether any of these four channels moves the real-wage ratio is UNMEASURED.** It is not inferred from
`AU_HH_COR` or `AU_U_GAP`. A re-run with the wage objects added closes it (~20 min, no model change). Until then
N2.2b's list above is ordered on the **capital and demand** objects only, and must say so.

## ⚠ The terminal-consistency detector I added was DEFECTIVE

I added a no-shock drift check to catch `au_ces_alpha = 0` breaking the held terminal. It fired `⛔ TERMINAL
INCONSISTENT` on **all five switches including BASE**, at ~56 % — because it measured `AU_K`/`AU_M` **level** drift,
which is BGP growth (`au_g_y = 0.5526 %/q × 100 q = 55.3 %`), not terminal inconsistency. It should have used **gap**
objects, which are flat at zero on a no-shock path.

**What survives:** the readings are near-identical across switches (56.07–56.97, `alpha=0` at 56.76 vs BASE 56.63),
so no switch changed the no-shock path's *growth*. That is weak reassurance, not verification. **Candidate (3)'s
terminal consistency remains UNVERIFIED** — stated, not assumed either way, and it only matters if that candidate is
pursued.

---

# PASS 2 — the wage objects added, and the drift detector corrected

Pass 1's object list carried no wage object, so it could not answer its own sharpest question. Pass 2 adds
`AU_RW_L`, `AU_W`, `AU_PQ_NM` and the composite `real_wage = 100·dlog(AU_W) − 100·dlog(AU_PQ_NM)` (`lr_probe`'s own
definition, and an LR3 **wall** object). ⚠ `AU_W`/`AU_PQ_NM` are true levels and take `dlog`; **`AU_RW_L` is a
fraction-class log level and takes ×100** — separate lists, reason written at the site, because giving them the same
treatment is the 100× seam.

## ⭐ The corrected drift detector WORKS, and fingers exactly the switch I flagged

| switch | no-shock **gap** drift \|Q200−Q100\| | verdict |
|---|---|---|
| BASE | 0.0211 % | flat |
| no user cost | 0.0398 % | flat |
| **K out of potential** | **0.0542 %** | ⛔ **terminal inconsistent** |
| no Taylor u-gap | 0.0379 % | flat |
| no Okun lfp | 0.0134 % | flat |

`au_ces_alpha = 0` is the only switch that trips it, at 2.6× BASE — confirming the concern raised *before* the run
rather than after. ⚠ It is only 8 % over my 0.05 threshold, and that threshold is my pick, not a measured one, so
this is a **mild** inconsistency: candidate (3)'s ratios are **suspect, not void**.

## ⛔ NO SWITCH FIXES THE REAL WAGE — the row's sharpest question, answered NEGATIVE

`eps_c` / `real_wage`, the one growing wall object above the LR3 floor:

| | BASE | no user cost | K out of potential | no Taylor u-gap | no Okun lfp |
|---|---|---|---|---|---|
| ratio | 1.397 | 1.020 | 0.887 | 0.913 | ⛔ 2.299 |
| **Q100** | −0.0563 | −0.0949 | −0.1061 | −0.1244 | −0.0264 |
| **Q200 level** | −0.0787 | **−0.0967** | −0.0940 | **−0.1136** | −0.0607 |

⚠⚠ **THE RATIO IMPROVEMENTS ARE COSMETIC, AND THIS IS A FINDING ABOUT THE METRIC.** Three switches pull the ratio
from 1.40 toward ~0.9 — and every one makes the **Q200 level WORSE**. They do not make the real wage *return*; they
make it reach a **wrong parked level sooner**, by raising Q100. Every switch leaves it 6–11× outside the 0.01 floor.

⇒ **The decay ratio presumes decay toward zero. On an object that PARKS, it measures approach-to-park, which is not
what LR3 asks.** The ratio must be read beside the level, never alone. **Pass 1's candidate ordering was built on
ratios and inherits this caveat** — it is an ordering on *speed of approach*, not on *whether the object returns*.

## What survives cleanly

- ⛔ **Okun is stabilising on the WAGE too** (1.397 → **2.299**), corroborating pass 1's capital result
  (`eps_s`/`AU_KB_NM` 1.053 → 26.447) from an **independent object**. Candidate (4) is doubly ruled out as a fix and
  recorded as a channel that must not be weakened.
- The real-wage problem is **specific to `eps_c`**: BASE ratios are 0.633 on `eps_s` and 0.107 on `eps_tp`, both
  already decaying.

## ⇒ N2.2b's BRIEF, as this row leaves it

1. **The four named candidates do not contain the real-wage channel.** A fifth candidate on the **wage block** is
   required, and this row did not identify it — naming one without measuring it is the kill clause.
2. For the **capital** objects, pass 1's ordering stands: `sigma_nm_w` safest, `au_taylor_u_r` most powerful but
   two-sided, `au_ces_alpha` mixed **and terminal-suspect**, `au_phi_lfp` ruled out.
3. **Acceptance must be stated in LEVELS, not ratios**, or a candidate can "pass" by parking sooner.
