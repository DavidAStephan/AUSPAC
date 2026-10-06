# FINDINGS — M6 STAGE 1: THE §1.-188 REFUSAL WAS OVER-CAUTIOUS, AND I WITHDRAW IT. A 3.39× FORCING CHANGE MOVED THE IRFs BY 1 %.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1(joint): 22dbd1892563 | repo-head: 69e8823f | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Executes `DECISION_RULE_M6S1.md` (P3.a, before any edit) under
`research/model_build/dd_twin_port/WORKFLOW_dd_twin_M6_LONG_RUN.md` §3.1–§3.2, gates **G1–G8 at their defaults**.
Follows §1.-188 (`5d664cab`). Production READ-ONLY, never run, never written.
**Nothing committed; the tree is left dirty.**

---

## §0 THE HEADLINE

| | before | after |
|---|---|---|
| ⭑⭑⭑ **the four `yhat_nm_dem` legs** | refused at §1.-188 | ⭑ **LANDED.** `:2211` `pQ_level_nm`, `:2231` `ln_ib_level_nm`, `:2257` `ln_n_level_nm`, `:3008` `ln_m_ne_eq` |
| ⭑⭑⭑ **the §1.-188 refusal** | *"would put a −10.85 pp drift into three LIVE LEVEL legs"* | ⛔ **WITHDRAWN. Median leg change 0.990×; p10–p90 0.928–1.035** |
| **Check C COVERAGE** | 47/377 = 12.5 % | ⭑ **50/377 = 13.3 %** (SUBST 12→14, PARTIAL 20→21, UNADJUDICATED 298→**292**) |
| `pilot_gate` | ALL PASS | **ALL PASS**, both passes — **no wall went near a bound** |
| IRF legs changed | — | **114 of 136, ZERO sign flips** |
| `TOTALGAP` / `INSIDE` | 100 / 11 | ⚠ **101 / 10** (DEFECT 29 → **29**, UNPORTED 71 → **72**) |
| Check B MEAN(LIVE) / sign | 98.4 / 98.3 / 32-32 | **unchanged** |
| Check F frozen / SHAREs | 2 / unchanged | **unchanged** |
| joint model | `endo 196 \| exo 67` | ⚠ **`endo 197 (aux 62) \| exo 67`** — P1 missed by +1 |
| guards | — | `B/C/F/L/R/S/T/V` **PASS** — **not one broke**; `X` 2, `Y` 1, `Z` pre-existing |

**Run TWICE.** Pass 2's `.done` token present and every report token identical; `diff_legs.py`
*"no leg changed — verdict, peak quarter or value. IDENTICAL."*

---

## §1 ⛔⛔⛔ WHAT I GOT WRONG THIS MORNING, IN FULL

`FINDINGS_M5_STEP_E.md` §2 refused four legs. The measurement behind it stands: `AU_YHAT_NM_DEM`
**does** trend −0.0828 %/q, **−10.85 pp** across the sample, and the mechanism is still explained to
three decimals. ⛔ **What does not follow is the refusal.**

> ⭑⭑⭑ **I MEASURED A PROPERTY OF THE HISTORY AND REFUSED ON A PROPERTY OF THE IRF, AND NEVER
> CONNECTED THEM.** The battery scores a **difference of two simulations from one launch point**. A
> deterministic drift enters both and cancels. My stated cost — *"a −10.85 pp drift into three LIVE
> LEVEL legs"* — is about the **level path**, which the battery does not score.

**MEASURED, with the four legs landed:**

| | value |
|---|---|
| regressor `sd` change, the three LEVEL legs | **3.39×** (0.034146 / 0.010077) |
| …of which survives detrending | 1.32× |
| ⭑ **median \|after\|/\|before\| across 117 comparable legs** | ⭑ **0.990** |
| p10 / p90 | 0.928 / 1.035 |
| legs moving > 1.3× | **1 of 117** (`eps_wdr/imports_pct`, −0.019 → −0.100, off a near-zero base) |
| sign flips | **0** |
| gate walls | **ALL PASS**, none near a bound |

⇒ **A 3.39× CHANGE IN A REGRESSOR PRODUCED A 1 % MEDIAN CHANGE IN THE SCORED OBJECT.** The
refusal's premise is refuted by the measurement it should have had. **WITHDRAWN.**

⭑ **THE TRANSFERABLE RULE, and it is the sibling of one this project already has.** §1.-167(4):
*a magnitude bound does not bound a sign.* Now: **A HISTORY STATISTIC DOES NOT BOUND AN IRF.**
`sd`, trend and correlation describe the *data a state is built from*; a certified leg is a
*difference of two model paths*. Neither implies the other, and the step between them is a run.

⚠ **WHAT IS *NOT* WITHDRAWN.** The trend is real and `AU_YHAT_NM_DEM` is still not production's
object: production's `yhat_nm_dem` is stationary **by construction** (`:3728` cancels `:2486`) and
the twin's is not. **It is still a port defect — it is just not an IRF-scored one, and its priority
falls accordingly.** The `PARTIAL` row and the four `.mod` comments are updated to say exactly that,
not deleted.

### 1.1 ⛔ AND THE DRIVER I WROTE ONE HOUR EARLIER HAD A DEFAULT THAT BUYS 14 % OF THE PROBLEM
`WORKFLOW_dd_twin_M6_LONG_RUN.md` **G1** defaults to *"anchor the cumulated object to its own
potential counterpart so the trends cancel by construction"*. Arithmetic on three measured trends
`[stated]`: `AU_Q_NM_DEM_L` realises **+0.3660 %/q** against its imposed
`au_w_qn_nm*au_g_qnm` = **+0.4372**, so the **de-drifted demand components carry −0.0712 of their
own**; `au_w_qn_nm × AU_QN_NM_L` trends **+0.4488**, giving the wedge **−0.0828** ✅.
⇒ ⭑ **86 % of the wedge is the components, 14 % the anchor.** G1(c) would leave −0.0712 %/q.
**Amended in `DECISION_RULE_M6S1.md` §1.1 before being acted on**, not silently dropped.

---

## §2 THE PREDICTIONS

| # | predicted | measured |
|---|---|---|
| **P1** | `endo`/`exo` unchanged at 196/67 | ⚠ **MISSED: `endo 197 (aux 62)`.** `diff(AU_YHAT_NM_DEM(-1))` needs a `t−2` lag and spawns an auxiliary that `diff(AU_Y_GAP(-1))` did not. **A repoint is not always structurally neutral, and I asserted it was** |
| **P2** ⭑⭑⭑ | **the stage's actual question**, with both outcomes pre-registered: either the legs move by ~the detrended ratio and no wall goes near a bound, or a wall breaks and the refusal is vindicated | ✅ **the first.** Median 0.990×, `pilot_gate` ALL PASS, 0 sign flips ⇒ **refusal withdrawn (§1)** |
| **P3** | `imports`/`pQ`/`employment`/`ib_nm` legs move; others through the chain | ✅ largest movers are `eps_g/business_investment_pct` 0.671×, `eps_wdr/imports_pct` 5.156×, `eps_tot_perm/imports_pct` 1.279× |
| **P4** | Check B unchanged | ✅ 98.4 / 98.3, 32/32 |
| **P5** | Check F frozen 2, SHAREs unchanged | ✅ |
| **P6** | COVERAGE rises by at most 4; *"I expect 0–2"* | ✅ **0 from the repoint** — the four production equations still carry terms the twin lacks. The **+3** in §0 is STAGE 2's adjudication, a separate cause, and is not credited to the repoint |
| **P7** | neither ratchet re-pinned | ✅ pins stand at 99 / 12 |
| **P8** | `pilot_gate` ALL PASS; guards at their pre-existing state | ✅ — and ⭑ **not one guard broke**, the first step in this series where `V`/`C`/`R`/`T` all survived first time |

**KILL CLAUSES: none fired.**

---

## §3 ⚠ WHAT GOT WORSE
- **`TOTALGAP` 100 → 101**, **`INSIDE` 11 → 10**. `eps_g/gdp_pct` and `eps_i/gdp_pct` left the
  certificate band; `eps_pop_bar/imports_pct` entered. `ATTRIBUTED-UNPORTED` 71 → 72 (`ib_nm` 6→7,
  `fiscal` 7→8, `supply` 6→7, against `imports` 4→3). **DEFECT unchanged at 29; no verdict class
  changed and no sign flipped.**
- ⛔ **NEITHER RATCHET RE-PINNED** (G7). They stand at 99 / 12, failing, as they have since §1.-176.
- ⭑ **This is G6 working as written**: the step removed a substitution — its justification — and the
  scoreboard got marginally worse. §1.-167(1) already ruled that is the right trade, and **the
  scoreboard is not the target.**
- **Checks U / W / I remain one unowned job.** Check X's 2, Check Y's `fiscal.m:36`, Check Z's 31 —
  all pre-existing, none touched.

---

## §4 ⭑⭑⭑ STAGE 2's FIRST PASS, AND A CLASS THE INVENTORY CANNOT EXPRESS

**Nine of the 22 candidate rows adjudicated by reading both equations. Six survived; three were
refused by Check C itself.**

**PORT ×3** — `ln_wdr_dd` (`:2470`) and `ln_wdr_cap` (`:2472`), both verbatim; and **`pcom_gap`
(`:2378`)**, where the adjudication turned on reading the **right file**: the twin's live
`AU_PCOM_GAP = AU_PCOM_L − AU_PCOM_BAR` (`consumption_joint.mod:1312`) is production's identity
exactly, while `mining.mod:196` carries an AR law that is the **belief companion and is never
cherrypicked**. ⭑ *Adjudicating from the block file would have got this wrong — the Zimic split
again.*

**PARTIAL ×1** — `ln_QN_nm` (`:2482`): every CES term reproduces, but the twin adds
`au_ces_gamma_l`, M5 STEP A's **declared normalisation**. Same reasoning that keeps `yhat_nm_dem`
`PARTIAL`.

**SUBST ×2** — `pQ_level` (`:2115`, a four-sector composite the twin has no sectors for) and
`ln_n_level` (`:2196`, a four-sector employment aggregation whose one twin series is already PORTed
against `ln_n_level_nm`). ⛔ **Not counted twice.**

### 4.1 ⛔⛔ CHECK C REFUSED THREE OF MY OWN ROWS, AND IT WAS RIGHT
I wrote `pi_m → AU_PI_M`, `dln_wdr → AU_WDR_L` and `ln_wdr → AU_WDR_L` as `SUBST` on the strength of
**the twin carrying those objects**. Check C's **S2** refused all three: *"maps to twin equation
`AU_WDR_L`, which does NOT exist"*. It is right — **`AU_WDR_L` is OBSERVED DATA with no law at all,
and `AU_PI_M`'s only law lives in the shared belief core, which is never cherrypicked.**
⭑ ***AN OBJECT THE TWIN HAS IS NOT AN EQUATION THE TWIN REPRODUCES*** — and "the twin has
`AU_WDR_L`" would have read as coverage in the one file whose entire purpose is to stop that
reading. Withdrawn, **with the reason left in place in the pin file rather than deleted**.
⚠ *This is Check R's lesson one level up, third time today in a different guard.*

### 4.2 ⭑ THE THIRTEEN LEFT OUT, AND WHY THAT IS THE FINDING
The remaining candidates — `dln_ib`, `dln_ih`, `dln_n`, `dln_k`, `ln_ib_m_level`, `ln_IB`, `ln_IH`,
`ln_N`, `ln_G`, `ln_x_level`, `ln_m_level`, `ln_IG`, `ln_Q_nm_dem` — are **one class**, and the
inventory's three relations cannot express it:

> **The twin COMPUTES production's quantity, but not as a separately-named equation.**
> Production writes `dln_ib = (ln_ib_level − ln_ib_level(-1)) + g_ib` and
> `ln_G = ln_G(-1) + dln_g`; the twin writes `diff(log(AU_IB))` inline and gives `AU_G` its growth
> law directly. `PORT` would inflate coverage with no equation behind it; `SUBST` is false (it is
> not a different object); `PARTIAL` is false (nothing is missing).

⛔ **So they stay `UNADJUDICATED` — which is honest but wrong-shaped**, because `UNADJUDICATED`
means *"nobody looked"* and somebody now has. ⚠ **The fix is a new relation class and it is NOT
built here**: it changes `make_coverage_inventory.py` **and** Check C's ratchet semantics, and
§1.-78 says never two at once. **Recorded as gate row G9 in the driver, with a default.**
⭑ **Sizing matters: 13 of the first 22 rows are this class, so plausibly a large share of the
remaining 292** — which makes it the highest-leverage thing left in STAGE 2.

---

## §5 WHAT THIS STAGE DOES **NOT** CLAIM
1. ⛔ It does **not** claim `AU_YHAT_NM_DEM` is now production's object. It is `PARTIAL`, it trends,
   and §1's withdrawal is about the **refusal**, not about the defect.
2. ⛔ It does **not** claim the trend is harmless in general — only that **it is not visible in the
   scored IRFs**. A forecast, a level projection or a longer horizon may see it.
3. ⛔ It does **not** build the trend guard (S1.1) or the trend repair (S1.2). Both were gated on
   P2, and P2 says neither is urgent. **They move to the M6 backlog with their priority stated.**
4. ⛔ It does **not** attribute the 114 moved legs individually — four legs changed object at once.
5. ⛔ No re-estimation, no ratchet re-pinned, nothing committed.

## §6 NON-NEGOTIABLES OBSERVED
Production **READ-ONLY, never run, never written.** **No re-estimation** (G5). Gate walls BLOCK —
none broke. Claims marked `[stated]` / `[inferred]`. ⭑ **A refusal I published this morning is
withdrawn in full at the top of this document, on a measurement that could have gone either way and
was pre-registered both ways; a prediction that missed (P1) is reported as missed; and a guard that
refused three of my own rows is reported as having been right.**

## §7 THE BACKLOG THIS STAGE HANDS ON
1. **G9 — the missing relation class** (§4.2). Highest leverage in STAGE 2; needs a guard change.
2. **`AU_YHAT_NM_DEM`'s trend** — real, `PARTIAL`, **not IRF-visible**; G1's default amended to
   need the anchor **and** a residual (§1.1).
3. **The trend guard** (proposed `check_gap_drift.py`) — still worth having, now clearly not urgent.
4. **The 279 rows STAGE 2 has not reached**, of which **25 are `PORTABLE NOW`**.
5. Carried: Checks **U/W/I** as one job; Check X S3/S4; Check Y `fiscal.m:36`;
   `eps_s/dwelling_investment_pct`; §1.-186(7)'s unverified `eps_i/imports_pct` inference.
