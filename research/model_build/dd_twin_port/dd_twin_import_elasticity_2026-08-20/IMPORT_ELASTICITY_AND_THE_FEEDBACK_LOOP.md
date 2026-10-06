# dd-twin §1.-78 — the import elasticity imposed on the right object, and the loop it was hiding

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 8823bb46 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

Executes `research/sessions_archive/NEXT_SESSION_dd_twin_import_elasticity.md`, which executes the principal's
ruling of 2026-08-20: **the twin's long-run import elasticity is 1.** Production untouched —
`dynare/au_pac.mod`, the gates, `dynare/pins/CURRENT_IRF_PINS.txt` and
`research/comparators/standard_shocks_2026-08-19/` were all READ, none regenerated. R6 holds.

Reproduce: `matlab -batch "run('dd_twin/run_pilot.m')"`.

---

## The one-line result

The ruling is implemented on production's own I-O index, and the port reproduces production's
compiled weights **bit for bit**. But the prompt's headline prediction — *"a unit elasticity
should push `T_valid` out a long way"* — was **right for the wrong reason, and only after a
second defect was found**. Imposing 1 on the shipped model collapsed `T_valid` from 132 to
**34**. The cause was not the elasticity. It was a **level of the output gap sitting in a growth
equation** in the business-investment host, shipped at §1.-77, which closes a positive feedback
loop through the demand identity — and the over-unit import elasticity had been *damping* it.

---

## ITEM 1 — the import-content-weighted index

### 1.1 The port, and it is exact

`AU_IAD_L` is the twin's port of `ln_d_iad_ne` (`au_pac.mod:3003`). Production's construction,
reproduced in `dd_twin/iad_weights.m` and again in `dd_twin/blocks/imports.mod`:

```
N        = Σ_i mu_i · w_i                          au_pac.mod:1713
w_iad_i  = mu_i · w_i / N                          au_pac.mod:1714-1720
```

`mu_i` = I-O import content per dollar (the `io_bridge` `imp_*` rows — **not** `leak_*`, which
adds net product taxes); `w_i` = steady-state expenditure share of GDP. The weights sum to one by
construction, which is exactly what makes "unit elasticity" a restriction on the index rather
than on the index times an arbitrary scale.

**CHECK A** (`blocks/imports.m`) recomputes production's `w_iad_ne_*` from the ported primitives
and compares against the compiled ll model in `dynare/aux/model_object.json`. Worst |diff| =
**0.000e+00** on all seven weights, at a 1e-14 wall. The twin is running production's
construction, not something that resembles it.

Shipped weights:

| leg | weight | note |
|---|---|---|
| consumption | 0.5146111235 | |
| non-mining business investment | 0.1856972441 | **`ig` folded in** |
| mining capex | 0.0372061771 | |
| dwelling investment | 0.0475176160 | |
| government consumption | 0.0833189426 | |
| exports | 0.1316488967 | |
| **sum** | **1.0000000000** | CHECK B |

### 1.2 ⚠⚠ The stated rationale for the ruling was wrong about the mechanism — the ruling is not

The prompt argued the weighted index *"grows FASTER than raw absorption BY CONSTRUCTION"* because
the `q_iad_*` intensities exceed one (`q_iad_cnr` = 1.251, `q_iad_xoth` = 1.411). **It does not
follow.** Every `q_iad_*` is a DERIVED RESIDUAL pinned so the value-weighted average is exactly
1:

```
q_iad_crent = (1 - (1-s_crent)·q_iad_cnr)/s_crent                        au_pac.mod:1655
q_iad_xres  = (1 - (1-w_x_res)·q_iad_xnr)/w_x_res                        au_pac.mod:1663
q_iad_xoth  = (1 - w_x_res·q_iad_xres - w_x_ag_val·q_iad_xag)
              /(1 - w_x_res - w_x_ag_val)                                au_pac.mod:1753
```

So they redistribute import content *across* sub-components and contribute **zero** aggregate
elasticity. Two consequences, both favourable:

1. the mechanism is the `w_iad_*` — **weighting** (government at 0.0833 against a 22.9%
   expenditure share, because `mu_iad_g` = 0.0959 is the lowest import content of any component)
   and **exports** (0.1316 here, **zero** in `AU_ABS = AU_YER − AU_X + AU_M`);
2. the twin's inability to build the `q_iad_*` sub-splits — no rent/non-rent consumption split,
   no resource/farm/other export split on the bridge — costs it **no aggregate elasticity at
   all**, only the composition refinement. That is a far smaller simplification than the prompt
   supposed. `[stated]`

Measured, on the twin's own sample: the weighted index grows **+0.8450 %/q** against raw
absorption's **+0.7899 %/q** over 124 quarters — faster, as predicted, by the mechanism above
rather than the one named.

### 1.3 The `ig` leg is FOLDED, not dropped

Production carries general-government GFCF as its own leg at the **highest** import content of
the six (`mu_iad_ig` = 0.2633). The twin has no public-investment series and does not need one:
`AU_IB_NM` is the ABS 5204 T64 15-market-industry GFCF benchmark and contains government-owned
entities' capital formation, and §1.-75 established independently that public investment must
already sit inside one of the twin's investment series (the demand remainder is −0.16% of GDP and
cannot hold it). **Dropping the leg would have put the weights at 0.9543 and silently turned
"impose 1" into "impose 0.954"** — the failure mode CHECK B exists to catch.

### 1.4 The decision rule, applied

Estimated freely on the new index first, per the prompt's rule written down before the run:

| | value |
|---|---|
| `au_m_abs` FREE on the weighted index | **+1.641350** (OLS s.e. 0.018297, R² 0.985186) |
| IMPOSED (shipped) | +1.000000 (R² 0.834766) |
| gap | +0.641350 |
| R² cost of the restriction | −0.150420 |

The estimate moved toward 1 when the object changed — 1.731 on raw absorption, 1.641 on the
weighted index — but **it is still materially above 1**, so the prompt's second row applies:
impose 1 anyway (the ruling is the principal's), report the free estimate and the gap, and do not
widen the index until the number comes out right. The index's construction is settled by
production's I-O bridge, and it was not touched after the regression was run.

⚠ **§1.-74's 1.731 is not a comparator for 1.641.** Different regressor, different restriction —
that is the whole finding, not a caveat to it. ⚠ **The OLS standard error is not a test**: this
is a levels regression of one log I(1) series on another, and the standard error is printed as a
scale, not as evidence for or against the restriction. `[stated]`

### 1.5 New guard: gate WALL 10

`AU_IAD_L` is built twice — in `data/build_dbase.m` (via `iad_weights.m`) to make the series the
target is estimated on, and in `blocks/imports.mod` as a compiled identity so it can be
endogenous in the joint model. Neither copy can be eliminated. **WALL 10** inverts
`res_AU_IAD_L` on history and requires machine zero: **0.000e+00** against a 1e-12 wall, with a
negative control showing that one weight wrong by 1e-6 would put 1.198e-05 there (1e+07 times the
wall). Its stated limit is in the report: it proves the two copies *agree*, not that either is
production's construction — that is CHECK A.

---

## ⚠⚠⚠ THE FINDING — a level gap in a growth equation, and what it was hiding

Imposing 1 made the forward baseline unsolvable. Diagnosed before anything was changed, by
parameter override on one compiled model, with `T_valid` computed on `tot_parking`'s own
definition (last quarter every demand share stays inside [0.5×, 2×] of its launch value):

| import elasticity | accelerator | `T_valid` |
|---|---|---|
| 1.6407 (free) | LEVEL | 132 |
| 1.0 (imposed) | LEVEL | **34** |
| 1.6407 (free) | OFF | 162 |
| 1.0 (imposed) | OFF | 163 |

**Read the last two rows first: with the loop cut, the import elasticity barely matters — 162
against 163.** The elasticity only ever looked decisive because it sets how much demand *leaks
out of* the loop. §1.-77 named "the ESTIMATED import elasticity on absorption (1.73)" as the
largest single contributor to the degenerate baseline; **that attribution is refuted by
measurement.** The over-unit elasticity was the damper, not the cause.

### What the loop is

§1.-77 shipped the business-investment accelerator as `au_binv_ygap*AU_Y_GAP(-1)` — the **LEVEL**
of the output gap — and disclosed one deviation from production: the **LAG**. That was the wrong
deviation to name.

* production's **business-investment** host reads the **CHANGE** in the gap, lagged:
  `+ ((yhat_nm_dem(-1) - yhat_nm_dem(-2))/w_qn_nm)*b3_ib` — `au_pac.mod:2231`;
* production's **dwelling** host reads a **CHANGE** contemporaneously: `b3_ih*(yhat_au -
  yhat_au(-1))` — `au_pac.mod:2185`.

§1.-77 took the timing from one host and the object from neither. And `au_pac.mod:2185` states
the doctrine in production's own words, about the leg production retired for exactly this reason:
*"in a growth equation a level gap implies a long-run level effect OUTSIDE the target"*. In the
twin it closes a positive feedback loop — a persistently positive output gap gives permanently
faster investment growth, which raises GDP, which widens the gap — and the demand identity
carries it round.

**The fix is a PORT, not a tuning:** the leg now carries `au_binv_ygap*diff(AU_Y_GAP(-1))`,
production's object at production's lag. Re-estimated free, it comes out **0.9954** against a
level-form 0.4606, with production's calibrated `b3_ib` = 0.69 printed beside it as a comparator.

### ⚠⚠ A preprocessor trap, generalised — and a prediction of mine that was wrong

`au_binv_ygap*(AU_Y_GAP(-1) - AU_Y_GAP(-2))` **aborts** `dynare-preprocessor` 7.0-arm64 on the
Path-B unguarded `std::optional` dereference (`optional:1179 ... Assertion
'this->_M_is_engaged()' failed`). §1.-73 recorded that trigger as *"two `diff(log(·))` terms
combined with `+` or `-`"*; **that description is too narrow**. `AU_Y_GAP` is a plain level
variable with no unary operator anywhere in the term. The mathematically identical
`diff(AU_Y_GAP(-1))` compiles.

I wrote the prediction "AU_Y_GAP is not a log, so this cannot trip the abort" into a `.mod`
comment before compiling. It was wrong, and it cost a run. Recorded in `dd_twin/README.md` rather
than quietly deleted. **RULE: write a difference with `diff()`, never as an explicit two-lag
subtraction, anywhere in a PAC host.**

---

## ITEM 2 — what the longer baseline unlocks, and what it exposed

### T_valid, the headline number

**142 → 163.** (§1.-77's memo says 137; the committed `tot_parking_report.txt` at `eda6b111`
says 142, and the committed artefact is what this is measured against.)

`T_ec` = 346 still exceeds it, so **WALL T2** (mining investment parks) and **WALL T3** (the
long-run elasticity equals the imposed `theta_ibm`) remain **UNAVAILABLE rather than false**, and
the script says so of its own accord — no code change was needed, which is the point of having
derived the horizon. Reported either way, as the prompt required:

* T2: |Q163 − Q143| = 4.190e-05;
* T3: dlog(IB_M)/dlog(PCOM) = 0.994617 against the imposed `theta_ibm` = 0.994900, |diff| =
  2.828e-04.

Both are *close*. Neither is claimed.

### The price sign — reported first, as instructed

**−0.002775 %/q @Q23 against a certified −0.0748 %/q @Q5. SIGN CORRECT.** §1.-76's load-bearing
result survives the re-specification. The magnitude is 3.6% of certified and the peak is late,
both attributed in the parity report.

### Monetary parity — SIGN PASSES ON ALL EIGHT

consumption −0.0754% @Q7 · business investment −0.0254% @Q5 · dwelling −0.0603% @Q6 · prices
−0.002775 %/q @Q23 · employment −0.0178% @Q6 · unemployment +0.0259 pp @Q12 · term structure
+0.0741 pp ann. @Q1 · exchange rate −0.0164% @Q7 (`fx_ok`).

⚠ **Business investment's peak moved Q20 → Q5 and its magnitude fell four-fold** (−0.1068% →
−0.0254%). That is the accelerator form change, not the import change: a difference accelerator
gives a sharper, earlier, smaller response than a level one, which is what a difference
accelerator should do. Said plainly, as §1.-74/-76/-77 said the earlier phase movements.

### Cutover package — 35 of 45 sign matches, and the import legs move toward production

Up from 34/45. 10 wrong-signed, 4 absent. The improvement is concentrated exactly where the
change bites — the import legs get much closer to the certified answers:

| shock, imports leg | twin/cert BEFORE | twin/cert AFTER |
|---|---|---|
| `eps_tot_perm` | 1.735 | **1.163** |
| `eps_wdr` | 6.658 | **3.628** |

⚠ **And GDP now OVERSHOOTS production on permanent real shocks**, where the twin used to
undershoot everything: `eps_tot_perm` GDP twin/cert 1.019 → **1.920**, `eps_wdr` 2.832 → 2.387,
consumption 3.7 → 5.9 and 4.2 → 3.4. A weaker import leak with no policy reaction to replace it
is the whole of that, and it is the same debt the next section measures. **`eps_ustar` GDP stays
right-signed** at +0.2254% against a certified +0.6119% (was +0.2101%), so §1.-77's supply→demand
result is intact.

Parity 3's government multiplier: **1.0403** (was 1.0413), both walls pass.

---

## ⚠⚠⚠ WALL T6 FAILS, AND IT IS NOT WIDENED AND NOT RECLASSIFIED

`tot_parking` WALL T6 — the real product wage equals TREND labour productivity in the long run,
both unit elasticities imposed, tested end to end — reads **4.085e-02 against a 5e-3 wall**.
`PARITY 2: WALL FAILURE`.

It would have been easy to reclassify it UNAVAILABLE alongside T2 and T3, and there is even a
half-argument for it: the twin's nominal level DIVERGES under a permanent real shock (§1.-74's
disclosed nominal unit root — no inflation target, no Taylor rule), so the wall is an *absolute*
level comparison on an exponentially growing object. **That is not the whole story and stopping
there would have been the convenient move.** Measured:

| Q | dlogW | residual | resid/dlogW | dU_GAP pp |
|---|---|---|---|---|
| 20 | 0.005129 | 2.361e-03 | 0.4604 | −0.235 |
| 60 | 0.035384 | 1.011e-02 | 0.2857 | −0.713 |
| 120 | 0.135942 | 2.552e-02 | 0.1878 | −1.658 |
| 163 | 0.263573 | 4.085e-02 | 0.1550 | −2.604 |

The absolute residual grows and the ratio falls, both monotonically — the signature of an error
correction *chasing* a growing nominal level, not of a restriction that is absent. **But the
third column is the finding: the slack gap NEVER CLOSES.** `AU_U_GAP` diverges monotonically to
−2.60 pp and is still widening at the horizon; the output gap reaches +3.48%.

The wage host loads a LEVEL of slack, `au_w_slack` = −0.002220. That is **legitimate** — it is a
Phillips curve and it is production's own form — but a Phillips curve is only well posed if the
slack it reads MEAN-REVERTS. Nothing in the twin makes it: **there is no Taylor rule and no
inflation target**, a named debt since §1.-75 where it was the attributed cause of parity 3's
crowding-out misses. The cumulated slack push on dlog W to Q163 is **+0.405**, an order of
magnitude larger than the 0.0408 miss — amply able to account for it.

⚠ **§1.-78 did not create this.** At §1.-77's import elasticity the same defect measured
3.443e-03 at Q142 — under the wall, and passing. Imposing the unit elasticity raised this shock's
real transmission about sevenfold (dlog C at the horizon 0.0132 → 0.0583), which pushed a
pre-existing miss through a wall it had been sitting just under. **The wall is doing its job**,
and the diagnosis is printed into `tot_parking_report.txt` rather than left in a session note.

**This is the third time a level-in-a-growth-equation question has decided something in this
twin**, and the two cases are not the same: the business-investment accelerator was a
*mis-ported* level and is now fixed; the wage Phillips leg is a *correctly ported* level whose
premise (mean-reverting slack) the twin does not yet supply.

---

## ITEM 3 — the I/K stock–flow closure: NOT DONE, and why

Left as the named debt §1.-77 opened. The prompt put it third and said explicitly *"it interacts
with ITEM 1 — both change the long-run composition — so do not run them together and then try to
attribute the result."* Item 1 turned out to require a second change (the accelerator form) whose
attribution took a four-configuration sweep to establish; adding a third simultaneous change to
the same long-run composition would have made the next session's attribution problem strictly
harder for no gain. It is unblocked and unchanged: the twin has a capital stock (`AU_KB`/`AU_KH`,
gate WALL 7) and production's closure is `dln_k = (1−δ−g)dln_k(-1) + (δ+g)(dln_ib − g_ib)`
(`au_pac.mod:2364`).

---

## Every token, from one run

13 blocks `ESTIMATED` · `PILOT GATE: ALL PASS` (**ten** walls, WALL 10 new) · `STEP 5 BELIEF
LAYER: ALL PASS` · `CUTOVER PACKAGE (§6 items 1, 4, part 5): ALL WALLS PASS` · `PARITY 3: WALLS
PASS` · `PARITY 1`: sign on all eight · **`PARITY 2: WALL FAILURE`** (T6, above).

Gate detail: WALL 1 replication worst 1.100e-07 on `AU_U`; WALL 2 identity residual 1.164e-10;
WALL 5 bijective at bit level; WALL 5b all five further companions; WALLs 7/8 machine zero; WALL
9 gap mean +0.000029; WALL 10 0.000e+00.

## Open

1. **The Taylor rule.** Promoted by this pass from "the reason parity 3's crowding-out legs miss"
   to **the reason a wall fails**. It is now the twin's largest single missing channel.
2. **T6 failing**, with the cause above. Not to be widened.
3. The I/K stock–flow closure (Item 3).
4. A structural NAIRU (bounded by §1.-76's circularity result), the PF half of scoping §6, and
   the STATE question — all unchanged.
5. ⚠ Still standing for the principal, untouched: `au_pac.mod:2489`'s comment contradicts its own
   equation at `:2147` (a 53.8% user-cost elasticity amplification). Production stays untouched
   until ruled on.
