# DECISION RULE — §1.-97 follow-up: settle the `a_pQ_u` re-opening

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**PRE-REGISTERED before any change.** The §1.-97 `pQ_nm` port re-verified the inherited `a_pQ_u`
exclusion in WALL 6's own units and the argument did not survive: the upper bound came out
**1.998e-03, ABOVE the 1e-3 wall**. The FINDINGS recorded the honest state — *"NOT confirmed and
NOT refuted"* — and named it as the next pass. This is that pass. Production untouched; R6 holds.

---

## §1 — Why the question cannot be settled without declaring the component

The bound is loose in exactly one place: it assigns the hypothetical `AU_U_GAP` component the
**largest h any declared ll component in the block carries** (3.8875e-02, `AU_I_GAP`'s, at a
perceived ρ of 0.9775). In a block-diagonal companion h is a function of the state's OWN
perceived persistence, and **nothing in `prices.mod` estimates `AU_U_GAP`'s perceived law.**
Estimating it means adding it to `esat_pq`; a companion member that is not a declared component
is outside the twin's established convention (every block's `var_model` eqtags are exactly its
component set). **So the measurement IS the change**, and the only honest way to run it is to
make the change and let the pre-registered wall decide.

## §2 — THE CHANGE (one component, the §1.-96 template)

`AU_U_GAP` joins `esat_pq` as a member with a PERCEIVED AR(1) law (`au_pq_ugap_ar_L1`, residual
`res_pq_ugap` — the block-local convention, because `supply.mod` owns the realized gap), declared
a **kind ll** component at `a_pQ_u_w`, `auxname pe_pq_ugap`.

⚠⚠ **UNITS — TWO bridges, and this is the block's third unit class.** Production's `u_gap` is
**FRACTION** class and the twin's `AU_U_GAP` is **pp**; production's `piQ_hat` is PERCENT and the
twin's target is a LOG LEVEL. So

```
a_pQ_u_w = a_pQ_u * 0.01 / 100 = -2.1e-06
```

**both bridges visible at the weight**, the 0.01 for fraction→pp and the /100 for
percent→log-level. This is the single place the block could acquire a 100× or a 10,000×, and it
is the reason the raw-coefficient argument was misleading in the first place. The value is READ
from `model_object.json`, never typed.

⚠ **No new state and therefore no new identity wall** — `AU_U_GAP` is already endogenous
(`supply.mod`'s Okun identity) and already carried by four other blocks' companions. What is new
is a WALL 6 row. Stated rather than skipped, as at §1.-97.

`pe_eval_names.m` gains `pe_pq_ugap`; `pilot_gate` WALL 6 gains the prices component-6 row.

## §3 — THE DECIDING WALL, stated before the run

**WALL 6 decides, and it is a WALL: it blocks.** `ratio = |a_pQ_u_w · h| · std(AU_U_GAP) /
dd_contribution` against the **unwidened 1e-3**.

* **ratio > 1e-3 ⇒ KEEP.** The component is materially loaded, `a_pQ_u` is a live production
  loading, and the §1.-75 exclusion was wrong on its arithmetic. Proceed through the full
  K-ladder.
* **ratio ≤ 1e-3 ⇒ REVERT, and that is a RESULT, not a failure.** The §1.-75 exclusion is
  vindicated on the right test rather than the wrong one, and the block keeps a *measured*
  disclosed absence in place of an *asserted* one. **The wall is NOT widened to keep the
  component** — that would be tuning a guard to admit a channel it exists to catch, which is the
  Check-J failure mode exactly.

⚠ **The bound predicts the answer is CLOSE.** 1.998e-03 is 2× the wall using the block's most
persistent state; `AU_U_GAP`'s own perceived ρ will be lower than `AU_I_GAP`'s 0.9775, so the
realised ratio must be **below** 1.998e-03 and may well land under 1e-3. **Both outcomes are
pre-committed to here so neither can be re-framed afterwards.**

## §4 — THE K-LADDER (only if WALL 6 says KEEP)

Identical to §1.-97's: K0 (no new wall — WALL 6 row only), K1 compile/aggregate, K2 mint,
K3 host NLS non-degenerate, K4 WALL 6, K5 `PILOT GATE: ALL PASS`, K6 `tot_parking ALL WALLS PASS`
with `T_shk` = 346 and T2/T3 evaluated, K7 `PF PHASE-2: PASS` + §6.3.

**Kill clauses**: any pilot wall fails or a negative control stops firing; `tot_parking` loses
`T_shk` = 346 or T2/T3; any NON-price block ESTIMATE moves outside 1e-6 relative; the §11.1 ruled
property breaks; `fx_ok` or any parity-1 sign leg flips — ⚠ **including WALL P8, the §1.-75
load-bearing price sign**, which is the leg most exposed here: `a_pQ_u` is NEGATIVE, so slack
LOWERS the desired price level, which reinforces the correct disinflation on a tightening. If it
does the opposite, that is a kill.

## §5 — PREDICTIONS, stated before the run

* **P-U1**: `au_pq_ugap_ar_L1` estimates **above** `au_pq_pigap_ar_L1` (0.2092) and **below**
  `au_i_gap_ar_L1` (0.9775) — the unemployment gap is persistent but not a near-unit root on this
  sample. A range, and it is allowed to be refuted.
* **P-U2**: the WALL 6 ratio lands **below 1.998e-03** (the bound must bind) and the honest prior
  is that it lands **below 1e-3**, i.e. REVERT. ⚠ Stated this way round deliberately: §1.-97's
  P-D was refuted by letting the weight carry the ordering, and the persistence term is what
  decides here.
* **P-U3**: if kept, parity 1's price leg moves by **less than `pQ_nm`'s inflation-gap component
  did** (which was ~1e-6 %/q), because the weight is 30× smaller again. Direction only.

**No magnitude is a target and nothing is tuned toward one.** Only WALL 6 and the K-ladder decide.
