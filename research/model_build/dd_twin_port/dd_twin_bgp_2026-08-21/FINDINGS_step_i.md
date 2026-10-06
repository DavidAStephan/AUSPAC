# dd-twin §1.-81 ITEM 3 step (i) — the twin's forward baseline has no trends in it at all

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a1f9f31c | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

Step (i) of the common-trend job scoped in `FINDINGS.md` beside this file. Decision rule
pre-registered in `DECISION_RULE_step_i.md`, written before the run and not edited after.
Reproduce (CWD = `dd_twin/model/`, by name): `trend_probe`, then `bgp_probe` (STAGE 5).
Production untouched.

---

## ⚠⚠⚠ C1 — the claim that moved the diagnosis, confirmed

`twin_baseline` builds the projection as `X0 = repmat(Xterm(last).data, T, 1)` — every exogenous
held at its last historical value. The prediction, written before the run, was that all five
exogenous trend drivers therefore grow at exactly zero on the projection.

| driver | projection growth /q | historical growth /q |
|---|---|---|
| `AU_NSUP_L` (trend labour supply, heads) | **0.000e+00** | 4.474e-03 |
| `AU_LSUP_L` (trend hours) | **0.000e+00** | 3.804e-03 |
| `AU_EFF_L` (trend efficiency) | **0.000e+00** | 3.158e-03 |
| `AU_UBAR` (NAIRU, pp) | **0.000e+00** | −3.259e-02 |
| `AU_WDR_L` (world demand) | **0.000e+00** | 1.064e-02 |
| `AU_PCOM_L`\* | 1.001e-02 | 1.076e-02 |

\* endogenous (`consumption_joint.mod:503`), follows its own law; not part of the claim.

**Confirmed.** Every forward baseline this twin has ever produced — every gate, every parity
exercise, every PF probe including §1.-81's — has run with **no population growth, no efficiency
growth and no world demand growth**. Whatever growth the baseline shows comes only from
block-internal constants, the PAC growth-neutrality terms and capital accumulation.

> **So "the twin has no balanced growth path" is upstream of every block.** It is not that the
> blocks drift apart from one another; it is that *nothing pulls them along a common trend,
> because there is no trend in the projection to be pulled along.* Step (i) is therefore "give the
> projection its trends", not "declare three parameters" — which is what the scoping assumed.

## The trend rates, from the twin's own data

Measured over the twin's own sample, halves shown so instability is visible (%/q):

| series | full | 1st half | 2nd half | stable |
|---|---|---|---|---|
| `AU_YER` | 0.7137 | 0.8387 | 0.5928 | no |
| `AU_NSUP_L` | **0.4474** | 0.4453 | 0.4493 | **yes** |
| `AU_LSUP_L` | 0.3804 | 0.3678 | 0.3926 | **yes** |
| `AU_EFF_L` | **0.3158** | 0.4933 | 0.1442 | no |
| `AU_IB_NM` | 0.9899 | 1.1677 | 0.8180 | no |
| `AU_K` | 0.6942 | 0.7007 | 0.6880 | **yes** |
| `AU_WDR_L` | 1.0642 | 1.4010 | 0.7387 | no |

**Negative control passes, restated.** `AU_LSUP_L = AU_NSUP_L + HRS_TR` (`build_dbase.m:399`), so
the difference of their measured growths must reproduce the trend-hours growth that
`data/supply_construction_report.txt` reports **independently**: −0.0338 / −0.1270 / −0.0567 %/q
by regime. Measured **−0.0669 %/q**, inside that range.

⚠ **That control is the restatement of one whose premise was wrong** — the sixth time in this
migration. Its first version asserted `AU_UBAR` must drift at ~0 because it is "trend-stationary by
construction". It drifts at −0.0326 pp/q, and **that is real**: Australian unemployment fell from
~11 % to ~4 % over the sample. The control was asserting something false about its own subject.

## The two theory relations, against the twin's own data

Production imposes `g_y = g_prod + g_pop` (`au_pac.mod:1194`) and `g_ib = g_y` (`:1196`).

* **Accounting**: `g_y − (g_prod + g_pop)` = **−0.0495 %/q**. Small — the twin's labour and output
  data are mutually consistent to within a twentieth of a point per quarter.
* **BGP restriction**: `g_ib − g_y` = **+0.2762 %/q**. Business investment genuinely outgrew GDP
  over the sample. Reported, not required, and imposed regardless per the coefficient policy.

## ⚠⚠ Where the pre-registered comparison against production breaks down, and it is my rule's fault

| rate | twin data | production | gap | rule's verdict |
|---|---|---|---|---|
| `g_pop` | 0.4474 | 0.3500 | +0.0974 | adopt twin, disclose |
| `g_prod` | 0.3158 | 0.4000 | −0.0842 | adopt twin, disclose |
| `g_y` | 0.7137 | 0.7500 | −0.0363 | **adopt production** |
| `g_ib` | 0.9899 | 0.7500 | +0.2399 | disclosed disagreement |

**The `g_pop` and `g_prod` rows are an object mismatch, not a disagreement.** Production's `g_pop`
is *population* growth. The twin's `AU_NSUP_L` is *trend labour supply in heads ex-NAIRU* —
population **×** trend participation — and Australian participation rose over the sample, so it
must grow faster. Symmetrically, production's `g_prod` = `g_y − g_pop` is output per head, while
the twin's `AU_EFF_L` is labour-**augmenting** trend efficiency. Different objects.

⚠ My pre-registered C4 rule assumed like-for-like objects and for those two rows they are not, so
**the rule was defective and its verdicts on those rows do not stand.** This is the §1.-79 /
§1.-49 failure mode — a comparison between different objects is not a disagreement to adjudicate,
it is a comparison that should not have been made. Recorded rather than quietly re-scored.

**The one like-for-like row is `g_y`** — real GDP growth against real GDP growth — and its gap is
**−0.0363 %/q**, inside the pre-set 0.05 band. *The twin's data and production's calibration agree
on total trend growth to within 0.15 %/yr, and the apparent disagreement is entirely in how it is
split between population and productivity, which they define differently.*

## What was implemented, and what it is worth

`twin_baseline(T, opts)` gains `opts.trend`, **default false**. With it on, the four genuine trend
drivers are extrapolated at their own measured historical drift — derived inside the function from
the same history the inversion uses, never typed, never read from production. They are log levels,
so a linear extrapolation in the log is a constant growth rate.

⚠ `AU_UBAR` is **deliberately excluded**: it is a rate in pp, not a log level, and extrapolating
−0.0326 pp/q for 400 quarters puts the NAIRU at −9 %. A trend in a rate is not a growth rate.
`AU_PCOM_L` is excluded because it is endogenous.

Measured side by side (`bgp_probe` STAGE 5), growth differentials against GDP, %/q:

| component | trend OFF | trend ON | improvement |
|---|---|---|---|
| `AU_X` | −0.5906 | **−0.0399** | 0.5507 |
| `AU_M` | +0.6747 | **+0.3477** | 0.3270 |
| `AU_IH` | −0.4761 | −0.3597 | 0.1164 |
| `AU_IB_NM` | −0.3727 | −0.3048 | 0.0679 |
| `AU_HH_COR` | −0.1203 | −0.0704 | 0.0499 |
| `AU_G` | −0.0008 | −0.0170 | −0.0162 |
| `AU_IB_M` | +0.6565 | **+0.6940** | **−0.0375** |
| **worst** | **0.6747** | **0.6940** | ratio 1.029 |
| **mean** | **0.4131** | **0.2619** | ratio 0.634 |

**Read both numbers, and the worst one governs.** A balanced growth path requires *every*
differential to be zero, so the maximum is the binding statistic — and it does **not** improve. But
it is dominated by one block, and the mean falls by **37 %**.

The single strongest confirmation that the mechanism is right is `AU_X`: **−0.591 → −0.040**.
Exports are driven by world demand, which was frozen; unfreeze it and exports track GDP almost
exactly. That is a per-block validation invisible in the aggregate.

⚠ **Solvability cost, reported because it is one**: the trend-OFF baseline solves to Q400, the
trend-ON baseline only to Q240. `T_valid` on the finer partition is **Q31 either way**, because
mining still leaves the band at Q32.

## Where this hands off

**`AU_IB_M` is now unambiguously the binding block.** Under trends-on it holds the largest
differential (+0.694 %/q), it is the only block that got *worse*, and §1.-81 measured its target
drift **constant to 0.00 across four disjoint windows** — a hardcoded deterministic +1.0 %/q
against a GDP that now grows 1.008 %/q. It is exactly the block the scoping named as step (ii)'s
first target, and step (i) has isolated it rather than merely predicted it.

⚠ **The default is not flipped.** `opts.trend` stays false until the principal rules: turning it on
changes the object every gate and every parity exercise reads, and the before/after above is
published precisely so that is a decision and not a side effect. Nothing inert was declared into
the compiled model — the trend rates live in the derivation layer until step (ii) wires them, which
is the Check-J discipline.

## Named, unresolved

* **The window choice is a calibration and is not settled.** `AU_EFF_L` is measurably unstable
  (0.493 → 0.144 %/q across halves) and the shipped drift uses the full sample. Whether a
  long-run trend should be calibrated on a sample containing the productivity slowdown is a
  question for the principal, and the second-half rates are in the report so the sensitivity is
  visible.
* **The trend-ON baseline solves 160 quarters less far.** Untested why.
* GDP growth under trends-on is **1.008 %/q**, above both the data's 0.714 and production's 0.750.
  That is a consequence of step (ii) being undone — the targets do not yet inherit the trend, so
  the blocks add their own drifts on top of it.
