# ⛔ DECISION MEMO — the stage-6 tolerance walls, and `res_decay`

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 2a1429b3 + P24 working tree | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

> ## ⚠⚠⚠ CORRECTION, 2026-08-23, AFTER THE RULING — §2.1 OF THIS MEMO CONTAINED A FALSE CLAIM
>
> §2.1 said *"PHASE is exact on both investment legs in parity 1"*. **It is exact on NEITHER**
> — `WALL P5q` reads twin Q15 vs certified Q11 `: false`, `WALL P7q` twin Q11 vs certified Q7
> `: false`. I took the sentence from `monetary_irf.m`'s own summary paragraph without checking
> it against the wall verdicts three screens above it — **in the pass whose entire finding was
> that a report's summary contradicts its own walls.** `git show 6d4a5587` shows `P5q` already
> `false` when the sentence was written: **it was never true for business investment.**
>
> **What it changes:** the ruling **stands** — its core (misses on magnitude, hits on structure;
> the absent content is permanent) rests on **SIGN passing 15 of 15**, which is verified. But the
> structural wall set is **smaller** than option C described: **sign + `fx_ok` + the direction
> legs, and NOT phase.** Implementation therefore **did not** demote phase — it is left
> **BLOCKING and RED**, and is put back to you as an open question (§7 item 4). Extending the
> demotion to cover it would have been the "widen until green" move the hard rules forbid.
>
> Corrected at the generator (the sentence is now derived) and guarded: **Check U section 3**
> now tests a report's prose against its own wall verdicts, and catches this defect at the
> commit that introduced it. Register §1.-120.

**For the principal. Nothing here is chosen; the session stops at this memo.** Scoping §9 item 4
reserved the parity tolerance walls to be *"ratified at cutover"*, and the roadmap's stage-6 row
makes that the first gate. Driver `research/sessions_archive/NEXT_SESSION_dd_twin_cutover.md` §2 and §3(4).

---

## §1 What is being ratified

Two provisional walls, set at §1.-66 from the G1 measurements, never yet ruled:

| wall | exercise | provisional value | where it lives |
|---|---|---|---|
| **W-R0** | twin-R0 vs certified ll-R0 | **1e-2** relative on peaks, sign + peak-quarter exact | parity 1, `monetary_irf_report.txt` |
| **W-PF** | twin-PF vs certified ll-R1 | **5e-2** relative on peaks, sign exact, peak quarter reported | §6.2, `pf_monetary_irf_report.txt` |

Both were *curvature-sized*, not zero: W-R0 because both sides are backward VAR solves and the
difference is a pure form change; W-PF because it adds m>1 native-MCE lag corrections and dd-form
GN differences to the measured 1.55e-3 curvature floor.

---

## §2 ⛔ THE MEASURED RECORD — every magnitude leg is outside its wall

**`[stated]`** — read this session from the live reports, tokens verified.

**W-R0, wall 1e-2** (`monetary_irf_report.txt`, relative peak miss):

| leg | miss | × the wall |
|---|---:|---:|
| consumption (P2) | 0.1521 | 15× |
| unemployment (P18) | 0.2192 | 22× |
| prices (P9) | 0.5770 | 58× |
| dwelling (P7) | 0.6791 | 68× |
| exchange rate (P16) | 0.7627 | 76× |
| business inv (P5) | 0.9259 | 93× |
| term structure (P14) | 1.4756 | 148× |

**W-PF, wall 5e-2** (`pf_monetary_irf_report.txt`, rel miss vs certified R1):

| leg | miss | × the wall |
|---|---:|---:|
| consumption | 0.5329 | 11× |
| unemployment | 0.6063 | 12× |
| prices | 0.6822 | 14× |
| GDP | 0.7346 | 15× |
| exchange rate | 0.8239 | 16× |
| term structure | 0.8704 | 17× |
| dwelling inv | 0.8708 | 17× |
| business inv | 0.9662 | 19× |

**15 of 15 magnitude legs miss, by 11× to 148×.** The nearest leg on either exercise is an order
of magnitude out. ⚠ **A wall that everything fails is not a wall; a wall widened until everything
passes is not evidence.** That is the driver's framing and it is exactly right.

### 2.1 And what PASSES, which is the other half of the record

* **SIGN passes on 15 of 15 legs**, both exercises, including the price leg that took three
  sessions and two block builds to localise (§1.-73/-75/-76) and `fx_ok` in every regime analogue.
* ⚠ **PHASE is exact on NO leg.** `[corrected 2026-08-23 — see the banner]` This bullet read
  *"PHASE is exact on both investment legs"*, which was false: `P5q` Q15 vs Q11, `P7q` Q11 vs
  Q7, `P3` Q30 vs Q10, `P10` Q37 vs Q5 — **4 of 4 phase walls fail.** The peak quarter is
  genuinely untuned (it is set by the EC speed, the AR lag and the expectation's persistence,
  all estimated on twin data with no reference to the certified answer) — but untuned is not
  the same as met.
* Every **structural** wall the twin carries is green: `PARITY 2 ALL WALLS PASS` (WALL T7
  included, since §1.-118), `PF E2/E3 ALL WALLS PASS`, `CUTOVER PACKAGE ALL WALLS PASS`,
  `PILOT GATE ALL PASS`, `PF PHASE-0/2 PASS`.

**The twin misses on magnitude and hits on structure, uniformly.** That shape is the ruling's
central fact and it is not what a mis-set threshold looks like.

---

## §3 ⚠⚠ THE ATTRIBUTION HAS CHANGED SINCE THE WALLS WERE SET — and this pass found the
## evidence document still saying otherwise

Until this session the §6.2 exhibit — *the artefact this ratification reads* — closed its
attribution with:

> *"These close at stage 3 (the belief-layer STATE port), which is exactly what this exhibit
> feeds: it is the measured pre-stage-3 record."*

**Stage 3 is CLOSED** (§1.-100: all six production PAC blocks read and adjudicated, the block
rollout complete) **and the misses did not close.** They narrowed — consumption's twin-PF leg went
37.4 → 46.1 % of certified and its backward leg 71.55 → 84.79 % — and stayed an order outside.
The sentence was corrected at the generator this pass (§1.-119); **it is flagged here because the
ratification would otherwise have been taken against a document promising the gap was temporary.**

The same block also asserted *"business investment additionally has no term-structure channel into
its target"*, which §1.-97 had already measured false **in the parity-1 report it cites as its
source** — the chain `AU_I_GAP → AU_I10Y_GAP → AU_RKB_GAP →` the target is live at every link, the
user-cost component carrying ~14 % of the peak against the demand accelerator's ~87 %. That makes
business investment a channel-**STRENGTH** miss (the §1.-79 **D2** debt), not a target-**CONTENT**
miss. Both corrections are in the working tree.

### 3.1 What remains absent is now largely PERMANENT — the fact the ruling turns on

`[stated]` from the register's stage-3 rulings:

| absent content | why it stays absent | register |
|---|---|---|
| `yh_ratio_hat` — **54.6 %** of production's consumption expectation | no twin state, none constructible | §1.-72 |
| `a_ih_ph` / `a_ih_pnew` (dwelling) | no house-price index, no IH deflator on the twin database | §1.-96 |
| `n_nm`'s population leg — the **largest** loading in `n_hat` | **KILLED at K7**: perceived ρ 0.9863, above the measured kind-ll ceiling (0.9775 works, 0.9863 does not) | §1.-99 |
| exports' `w_x_res` + `w_x_ag` — **61.6 %** of that block's weight | unconstructible; disclosed in the block before it was run | §1.-100 |
| production's 23–24-state gap-space belief VARs | the twin's companions are 2–4-state reduced fits, **by design** (Design II) | §1.-71/-89 |

**No scheduled work closes these.** A wall the legs are expected to reach is a wall waiting on work
that does not exist on the roadmap.

---

## §4 THE OPTIONS, with costs

### Option A — RATIFY AS WRITTEN (1e-2 / 5e-2), and let the cutover gate list carry them red
The walls state the ambition and are never tuned. **Cost:** the twin's headline parity items are
permanently `WALLS MISS` in the shipped battery. That is the **§1.-56 problem institutionalised** —
a red that is always red trains every reader to skip it, and the next red that *means* something
arrives in a column nobody reads. It also makes "cutover" a state the exit criterion cannot
express, since production's role is handed over while two walls stand failing.

### Option B — RE-SET THE MAGNITUDE WALL TO A LEVEL THE MEASUREMENT SUPPORTS
E.g. 1.0 relative (order-of-magnitude agreement) — which 14 of 15 legs pass and the term structure
(1.4756) does not. **Cost:** this is the reading the driver warns against. The level would come
from the very numbers being walled, and no independent quantity fixes it. ⚠ It also *understates*
what the twin does deliver — a wall at 1.0 passes a leg at 7 % of certified, which is not a
correctness statement anyone should want to publish. **Not recommended, and stated so.**

### Option C — RATIFY A STRUCTURAL WALL; DEMOTE MAGNITUDE TO A COMPARATOR (recommended)
Ratify as the **cutover wall** the statistics the twin meets and that carry the correctness
content: **sign on every leg, `fx_ok` in every regime analogue, the direction legs (long rate
rises, unemployment rises, employment falls), the E2/E3 ranking and no-FG-puzzle shape,
PARITY 2/3, the cutover package, GN identity, PF zero-path/reversion/parking.**
⚠ `[corrected]` this clause originally also listed *"peak-quarter exactness where parity 1
already achieves it"* — parity 1 achieves it **nowhere**. **Phase is therefore NOT part of the
ratified structural set and was NOT demoted either**: it stays a blocking wall, currently red.
See §7 item 4. Keep **relative magnitude as a per-leg
COMPARATOR** — printed beside every leg, with its provisional 1e-2 / 5e-2 reference retained as
the *published ambition*, obliging re-verification and disclosure but computing **no pass/fail
flag** (the 2026-08-18 ruling's own machinery, applied deliberately rather than by drift).

**Cost, stated plainly and not minimised:** ⚠⚠ **this is a real weakening.** By the 2026-08-18
ruling's own test — *does a gate script compute a pass/fail flag from it?* — magnitude stops being
a wall the moment the flag stops being computed. The twin would then have **no blocking test that
its responses are the right SIZE**, and the register must say so in those words. What makes it
defensible rather than convenient is §3.1: the magnitude gap is attributed to content that is
**measured absent and not scheduled to arrive**, so a blocking magnitude wall tests the roadmap,
not the model.

### Option D — RATIFY PER-LEG, EACH WALL GATED ON ITS OWN ATTRIBUTION
Keep a blocking magnitude wall only on legs whose absent content is closed or permanently
disclosed, and comparator-only elsewhere. **Cost:** the honest per-leg answer is that *every* leg's
attribution is now "permanently absent content", so D collapses into C with more machinery — unless
the principal judges some leg's miss (e.g. the term structure at 148×, where §1.-97 measured the
whole chain live) to be a **model** defect rather than a content gap. ⚠ **That judgement is
available and this memo does not make it**: the term structure is the one leg whose channel is
measured live at every link and still misses by the largest factor of any leg on either exercise.

---

## §5 ⛔ SECOND RULING IN THE SAME MEMO — `res_decay` = 1.0

Driver §3(4). The shipped convention carries each PAC host's launch disequilibrium at its
12-quarter trailing mean, **forever** (`res_decay` = 1.0). Rule H's legs **H4/H5** (`res_decay`
0.99 / 0.95) read that disequilibrium instead as something the economy **closes**. §1.-105 measured
them; **the choice was never put to the principal**, and it is an economic judgement, not a fit
statistic.

* **`res_decay` = 1.0** says: the launch gap is a standing feature of the economy the model does
  not represent, and a forward exercise should keep it. It is the conservative choice for a
  *level* exhibit and it is what WALL T7 currently passes on.
* **`res_decay` < 1** says: the launch gap is disequilibrium and the economy closes it. That is
  what the model's own error-correction terms assert, which is an argument that the carry should
  decay at *the block's own EC speed* rather than at a chosen constant.
* ⚠ Either way, **caveat 3 stands**: the convention hard-codes a fitted mis-specification into
  every forward exercise. Decay bounds how long it is carried; it does not remove it.

**Recommendation:** rule `res_decay` = 1.0 **explicitly** (rather than by default), and record the
per-block-EC-speed variant as a named, unmeasured alternative. A default that has never been ruled
is the §1.-105 pattern, and this chain has now spent thirteen passes on the last one.

---

## §6 What this memo does NOT decide, deliberately

* It does not pick a wall (driver §2: *"It should not pick a wall"*).
* It does not reopen `res_carry` — ruled at §1.-118, shipped, four caveats written at the site.
* It does not touch the **gate walls**, which block: SANE magnitude, nominal bounds, reversion,
  FX sign/phase, BK determinacy, identity residuals, every ratchet pin. Those are correctness
  assertions and nothing here proposes weakening one.
* ⚠ It does not pay **D1's economics debt** — the gap-identified, circular NAIRU (§1.-76).
  §1.-105 dissolved the "+6 % boom" as *evidence* for it; the debt is untouched and stays open.

## §7 What is needed from the principal

1. **W-R0 and W-PF**: option A, B, C or D — and if C or D, explicit acknowledgement that the twin
   ships with no blocking magnitude test, in the register, in those words.
2. **The term structure**, if D: content gap or model defect? (148× on W-R0, chain measured live.)
3. **`res_decay`**: rule 1.0, or commission the decay measurement.
4. ⚠ **NEW, and it exists because of the correction above — PHASE.** 4 of 4 peak-quarter walls
   fail in parity 1 (`P3` Q30 vs Q10, `P5q` Q15 vs Q11, `P7q` Q11 vs Q7, `P10` Q37 vs Q5), and
   §6.2 does not wall phase at all. The implementation left phase **blocking and red**, so
   `PARITY 1` now reads `TIER 1 STRUCTURAL PASS; TIER 2 PHASE MISS`. Three ways forward, and
   **none is taken**: (a) leave it blocking and red, the honest default and what ships today;
   (b) demote it to a comparator alongside magnitude, which is consistent with option C's logic
   but is a second weakening and must be ruled, not inferred; (c) treat phase as the one parity
   dimension worth *chasing*, since the peak quarter is set by estimated speeds rather than by
   absent belief content — which would make it the first parity target with a route to green.

---

## §8 IMPLEMENTATION RECORD (added after the ruling, §1.-120)

Ruled by the principal on 2026-08-23 (*"implement what you recommend"*). Executed under
`DECISION_RULE_P25.md`, pre-registered before any edit.

* **Option C is live** in `dd_twin/parity/monetary_irf.m` (W-R0) and
  `dd_twin/parity/pf_monetary_irf.m` (W-PF), and **nowhere else** — `pf_gates_twin`'s `W3e`
  jumper-reversion wall is a correctness assertion, not a parity comparison, and was not touched.
  It still reads `WALLS MISS`, correctly.
* **Tokens now carry the demotion** (clause K3 forbids a bare pass):
  `PARITY 1 (monetary): TIER 1 STRUCTURAL PASS; TIER 2 PHASE MISS; 7 of 7 TIER-3 COMPARATORS
  OUTSIDE BAND` and `PF PARITY (§6.2 …): TIER 1 STRUCTURAL WALLS PASS; 8 of 8 TIER-3
  COMPARATORS OUTSIDE BAND — MEASURED, ATTRIBUTED, NOT WALLED`.
* **The 1e-2 and 5e-2 bands are RETAINED and printed** on every leg with its multiple of the
  band. They are no longer flags.
* **The cost is written at both sites, in the words the register carries**: *the twin ships with
  no blocking test that its responses are the right size.*
* **No measurement moved**: every peak, peak-quarter verdict, relative miss, magnitude-table row
  and solve residual is bit-identical to the pre-ruling record (`P25_verification.txt`).
* **`res_decay` = 1.0 is ruled explicitly** at `twin_baseline.m`, with the per-block-EC-speed
  variant recorded as a named, unmeasured alternative (H4/H5's constant-decay legs are *not* it:
  they impose one rate on ten blocks whose measured EC speeds run 0.0284 to 0.0790).
