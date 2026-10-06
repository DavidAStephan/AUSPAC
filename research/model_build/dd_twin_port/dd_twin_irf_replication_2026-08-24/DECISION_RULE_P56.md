# DECISION RULE P56 — PORT ROW #1 (RE-ORDER RULE R2): **pQ ALONE**, the price HOST, wages native

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: fd1ba3158293ea70de260c09a5f3b1e51848f4df (VERIFIED = `git hash-object dd_twin/model/consumption_joint.mod` AND = twin_model_object.json's stamp.mod_sha1, at session start) | repo-head: d1e7a1f3 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 -->

**PRE-REGISTERED BEFORE ANY EDIT OR RUN.** Driver `research/sessions_archive/NEXT_SESSION_dd_twin_PQ_FIRST.md` §1
**row 1**, which executes **RE-ORDER RULE R2** (`REORDER_RULE_R2.md`, register §1.-144). Numbering
tracks RUNS: P52, P53, P54, P55 → **P56**. ⚖ R2 is a SPLIT and the principal may veto it (R2 §4);
this rule runs the split as R2 wrote it, and nothing in it forecloses the veto.

Standing rulings this rule obeys: §1.-136 FULL FIDELITY FIRST · §1.-140(1) · no sign licensed ·
Check Z is the acceptance wall · comparator bands are WARNINGS, gate walls BLOCK.

---

## §0 BASELINE, VERIFIED BEFORE ANYTHING (driver §2 step 1)

`git hash-object dd_twin/model/consumption_joint.mod` = `fd1ba3158293ea70de260c09a5f3b1e51848f4df`
= `twin_model_object.json`'s `stamp.mod_sha1` ✅ (counts 132 endo / 82 declared / 50 aux / 48 exo /
265 param). HEAD `d1e7a1f3`; `dd_twin/` and `documentation/` clean (the only dirty files are the
driver, R2 and the register — the ruling's own artefacts). `model_facts.py --check`: **FRESH**,
`mod_sha1=81152876…`. `git apply --check p55_code.patch`: **applies forward** ✅.

| guard | verdict |
|---|---|
| Check W `check_frozen_parity` | **PASS** (11 frozen files, no drift, 11 tokens) |
| Check V `check_provenance` | **PASS** (NC1/NC2 fire) |
| Check T `check_twin_claims` | **PASS** |
| Check X `check_twin_structure` | **PASS** (1 adjudicated EXPECTED) |
| Check U `check_twin_irf` | **PASS** |
| Check Y `check_twin_alignment` | **PASS** |
| Check Z `check_equivalence` | **FAIL (14 findings)** — the pinned state, not a broken guard |

Live token, byte-identical to the driver's §0:

```
EQUIVALENCE (DIAGNOSTIC): INSIDE 4; NEAR 9; ATTRIBUTED-LEDGER 0; ATTRIBUTED-UNPORTED 93
[mining 1, ib_nm 9, employment 15, housing 5, pQ 4, wages 5, exports 11, imports 10,
fiscal 10, policy 13, financial 8, consumption-remainder 2]; NULL 18; DEFECT 14
```

Sealed PF PHASE-2 reference (the record, `probes/pf_phase2_report.txt:61-62`): live seed relres
1.968e-15 on `AU_HH_DIR` @Q396; terminal fixed point **2.633e-11** (wall 1e-10).

---

## §1 THE OBJECT — P55's price port, verbatim, and NOTHING of its wage port

### §1.1 What lands (= `p55_code.patch` MINUS the wage port)

`git apply research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/p55_code.patch`, then in `blocks/wages.m`
the four `set_param_value` targets of `port_w_blk` are **NOT applied** — the block estimates natively,
exactly as at HEAD — and the headers of `wages.mod`, `wages.m` and `run_pilot.m` are re-worded so the
wage derivation is stated as **DERIVED AND DEFERRED TO ROW 4** (Check T reads those comments as
falsifiable claims). The `WAGES BLOCK:` token stays **`ESTIMATED`**.

The price host, every value READ from `model_object.json` (`DECISION_RULE_P55.md` §1.2–§1.3 is the
derivation; it is not repeated here and it is not changed):

| # | production | value | twin parameter | ported value | derivation |
|---|---|---|---|---|---|
| 1 | `b0_pQ` | 0.2577 | `au_ecm_pac_pq` | **+0.2577** | 1:1 (both EC gaps own-unit); native comparator 0.0491 |
| 2 | `b1_pQ` | 0.3037 | `au_pq_pac_L1` | **+0.3037** | 1:1; native 0.3099 |
| 3 | `gamma_ulc_nm` | 0.3488 | `au_pq_ulc_sr` | **+0.3488** | 1:1 **on a `pibar`-netted regressor**: the host gains `− au_pq_ulc_sr*AU_PIBAR/100` as a SECOND additive regressor sharing the parameter (§1.-73: never one bracketed regressor). Without the netting the coefficient injects ≈ +0.2 %/q of permanent inflation — a GN break |
| 4 | `b2_pQ` | −0.076 | `au_pq_ygap_sr` (NEW) | `b2_pQ / w_qn_nm / 100` | aggregate→non-mining, then percent→fraction |
| 5 | `gamma_uck_nm` | 0.1878 | `au_pq_uck_sr` (NEW) | `gamma_uck_nm / 100` on `diff(AU_RKB_GAP)` | percent/q→fraction; K6 mean-zero assert on `AU_RKB_GAP` |
| — | `theta_rer`, `rho_pQ_aux`, `a_pQ_GST`, `theta_cost` | | | **S-3, unchanged** | sized in `DECISION_RULE_P55.md` §4 |

**The re-mint is kept and is a correctness fix** (§1.-143(5), R2 §3): `pac.update.expectation('pac_pq')`
is called **after** the `set_param_value` port, because h and the GN correction are functions of the
host's own EC and lag coefficients. `blocks/wages.m` keeps its post-NLS `pac.update.expectation('pac_w')`
call too: with no port between NLS and the call it is numerically a no-op (the NLS leaves h at the
native fit and the call re-derives the same h), and it is left in so that row 4 inherits the correct
order rather than re-discovering it.

### §1.2 What this configuration IS, and how it differs from the thing that was measured

- **L4 measured**: complete price host + wage host at PORTED speeds + wage mint at ported speeds
  (GN 0.0547). Terminal fixed point 4.425e-16.
- **P56 ships**: complete price host + wage host NATIVE + wage mint native (GN 0.2202). **A different
  model.** R2 §3: *predict PASS, predict no number*. The only difference from L4 is the wage block,
  and PHASE-2 never reads an h-vector (the MCE transform replaces the expectation with
  `PE = (1−ec)·β·PE(+1) + ec·ΔTARGET`), so on the phase-2 walls the difference reduces to
  `au_ecm_pac_w` 0.055 → 0.0662, `au_w_pac_L1` 0.4979 → −0.0005, `au_w_prod_sr` 0.5021 → 0.2193,
  `au_w_slack` −0.001834 → −0.002220. The **backward** walls (PILOT GATE, PARITY 1–3, PHASE-0) see
  the wage mint difference in full.

### §1.3 Hygiene landing in this cycle (driver §1a, re-queued for the third time — all inside the patch)

1. `parity/monetary_irf.m:460`'s stale *"production b2_c = −0.0137"* bullet (live **0**, CLOSED NEG
   2026-08-18, `au_pac.mod:3925`).
2. The Taylor *"free estimates land on production's"* bullet below it.
3. `blocks/consumption.m`'s self-erasing native archive → the `comparator`-header re-run pattern.
4. `prices.m`'s typed comparator literals → `pprod(...)` reads.

Named tokens in the register entry. None moves a number in the price port.

---

## §2 PREDICTIONS — scored after the run, not adjusted before it

- **P56-A (the pQ ratchet — the row's headline, carried forward from P55-A unscored).** All four
  `pQ`-attributed legs are `cpi_inflation_qtr_pp` (`equivalence_report.txt:110,164,382,490`), each
  missing tiers 2 and 3 in the same direction: peak 23–38 quarters late and 1.8×–10× too small.
  P55 measured the mechanism on PARITY 1: the monetary inflation peak moved −0.042693 @Q28 →
  −0.097796 @Q18 (cert −0.0748 @Q5). **Predicted `pQ` 4 → 0–2.** ⚠ P55's PARITY 1 number was
  measured WITH the wage port; P56's will differ. The prediction is about the ratchet count, not
  that number.
- **P56-B (the wages ratchet — honest).** The wage block is NOT touched. Its five legs are all
  `consumption_pct` and reach Check Z through the consumption income object (row 3). A faster price
  block changes `AU_HH_DIR = COE/PQ` on every shock, so these legs CAN move. **Predicted `wages`
  5 → 5 ± 1**; a fall is not credited to this row, a rise above 5 is K3(ii).
- **P56-C (PF PHASE-2).** Terminal fixed point **PASS** (wall 1e-10). **No number predicted**;
  4.425e-16 is NOT the prediction (R2 §3). Direction relative to the sealed 2.633e-11: not predicted.
  The live seed: PASS.
- **P56-D (WALL 6 — predicted from the mint BEFORE running, driver §1a).** Verdict **IDENTICAL**
  (every row `true`, negative control fires). The NUMBERS move on the `prices` rows because h scales
  with the host's EC speed and the pQ block is re-minted at 0.2577: P55 measured the dd reference
  2.721e-05 → 1.410e-04 and `component6 (a_pQ_u_w)` 1.268e-03 → **2.093e-03**. The pQ mint in P56
  is the SAME as P55's (same port, same re-mint), so **predicted: the six `prices` WALL 6 rows
  reproduce P55's numbers to reporting precision**; the `wages` mint rows stay at the sealed
  (native) numbers. If the `prices` rows differ from P55's, the mint is not what §1.-143(5) says it
  is, and that is a measurement about the mint, not a licence.
- **P56-E (tokens).** Retained: `PILOT GATE: ALL PASS`, `PARITY 2 … ALL WALLS PASS`,
  `PARITY 3 … WALLS PASS`, `CUTOVER … ALL WALLS PASS`, PF PHASE-0 `PASS`, PF PHASE-2 `PASS`,
  PF PARITY, PF E2/E3, PF GATES, `DESIGN II MINT: ALL PASS`, `STEP 5: ALL PASS`,
  `PAC HOST PROBE: REPRODUCED`, RB3A `KILL at K0`, **`WAGES BLOCK: ESTIMATED`** (unchanged).
  May move in their counts: PARITY 1, SHOCK BATTERY, PHASE ATTRIBUTION. ONE block token changes:
  `PRICES BLOCK: ESTIMATED` → **`PRICES BLOCK: PORTED`**.
- **P56-F (dims + provenance).** ONE new auxiliary (`diff(AU_RKB_GAP)`, unlagged), TWO new
  parameters. **Predicted 132 → 133 endo, 82 declared, 50 → 51 aux, 48 exo, 265 → 267 param**
  (P55 measured 133 endo on the same encoding). Check V: `au_ecm_pac_pq`, `au_pq_pac_L1`,
  `au_pq_ulc_sr` reclassify ESTIMATED → **PORTED**; `au_pq_ygap_sr`, `au_pq_uck_sr` new, **PORTED**;
  the four wage parameters stay **ESTIMATED**; no OPEN, no UNTAGGED, no value mismatch. S02's
  dimension sentence is updated to the exported counts (Check U).
- **P56-G (the knock-on).** `wages.m` derives the real-wage-gap root from both ECs:
  `1 − (au_ecm_pac_w + au_ecm_pac_pq)` = `1 − (0.06622 + 0.2577)` = **0.67608** (P55: 0.6873, sealed:
  0.8847). Inside the unit circle. The nominal-level unit root (D3) is UNCHANGED; no wall may be
  written as if it were paid.
- **P56-H (PARITY 2 T7, the LEVEL wall most likely to move).** Predicted **inside**. P55 measured
  −0.00386 → −0.00447 with the wage port; the number is not predicted here, only the verdict.
- **P56-I (PARITY 1, measured not predicted, recorded so it is compared).** P55's side results —
  inflation peak −0.0978 @Q18, consumption peak −0.9956 @Q13 with `reverts by Q60` true, WALL P5q
  Q11 → Q10 — were all measured with the wage port. Each is re-read here and the difference from
  P55 is **attributed to the wage block being native**, which is the only change.

---

## §3 KILL CLAUSES — symptom only, no wall touched, no band moved

- **K1.** Any TIER-1 wall fails (PILOT GATE; PARITY 2 T1–T7; PARITY 3; CUTOVER; PF PHASE-0/2 and the
  three PF exhibits) → **stop, diagnose, preserve**.
- **K2.** A nominal path breaches SANE/nominal bounds, or reversion fails → stop and diagnose.
- **K3 — P52's, with P54's accounting definition, inherited verbatim.** KILLED if **either**
  (i) the run creates **any DEFECT not on `equivalence_pin.txt`**, or
  (ii) any block's `ATTRIBUTED(unported:<block>)` count exceeds
  `pin(<block>) + (that block's pinned DEFECT lines this run retires)`.
  ⚠ **The second term is ZERO for every block**: none of the fourteen pinned DEFECTs is attributed
  to `pQ` or `wages`. So (ii) reduces to *no block's count may rise above its pin*. Stated before the
  run. **No leg may newly become unported; the PIN MOVES DOWNWARD ONLY** — a raw count above its pin
  is reported as-is, never written in.
- **K4.** Any token outside P56-E's named set moves → **S-1**.
- **K5.** This row fails twice with different approaches on **its own object** → **S-4**. ⚠ Row 1's
  object under R2 is the PRICE HOST. P55 was killed on the WAGE object, so P55 does **not** count
  as this row's first failure on its own object; a P56 kill on the price host is the FIRST.
- **K6.** A newly-declared regressor's dbase mean exceeds 1e-3 where the construction claims
  mean-zero. `AU_RKB_GAP` is asserted in `prices.m` before the run.

### §3a THE DIAGNOSTIC LADDER, pre-registered so a kill is ISOLABLE in one pass

If K1/K2 fires, the diagnosis runs `pf_phase2_probe` (⚠ editing **BOTH** sources —
`simulation/estimation/*/parameter-values.inc` AND `dd_twin/model/consumption_joint.mod` — and
using `pgrep -x MATLAB`, one wait-loop at a time; a 4-significant-figure-identical result is a
broken probe):

| rung | configuration | what it isolates |
|---|---|---|
| M0 | P56 as shipped (the killed pass) | the reference |
| M1 | M0 with the wage h/GN swapped to L4's values (`h_pac_w_constant` 0.003943607648015919, `h_pac_w_var_AUX_DIFF_11_lag_1` 0.0114060961665212, GN 0.05465055879874914) | **the wage MINT** — expected inert on phase-2 (it reads no h); if M1 ≠ M0 in the 4th figure the phase-2 transform reads more than the EC speed |
| M2 | M0 with the four wage speeds at P55's ported values (= L4 exactly) | the wage SPEEDS — expected to reproduce 4.425e-16; a control that the probe is live |
| M3–M6 | P55's L1–L4 with the wage block native | which price coefficient bites when wages are native |

If the kill is on a BACKWARD wall (PILOT GATE, PARITY 1–3, PHASE-0), the ladder is M1 first: that is
the only place the wage mint can be read.

⛔ **No rung is shippable.** M2 = L4 = the refused half-port configuration; M1 is a mint that does
not belong to its equation.

---

## §4 S-3 ITEMS — unchanged from P55 §4, listed so nothing is silently dropped

`rho_pQ_aux` 0.334 (long-run target response 1.5015× too small) · `theta_rer` 0.0067 (needs a
de-drifted VA price; §1.-63 class) · `a_pQ_GST` 0.05 (not constructible) · `theta_cost` 0 (CLOSED).
The wage S-3 items (`lambda_rw` 0.03, `kappa_spill·share_n_m` 0.007816) move with the wage port to
row 4 and are not this row's.

---

## §5 THE TRAPS THIS ROW WALKS INTO — named before the run (driver §3, all live)

- **F-1** two unary-op terms in one PAC-host regressor = hard abort → two additive regressors.
- **F-2** the self-erasing archive → `comparator` headers, natives re-run every cycle.
- **F-3** `wages.m:48` parses `prices_block_report.txt` for `au_ecm_pac_pq` → the PORTED value stays
  the first `=`-form match; the native comparator prints without `=`.
- **F-4** Check V matches `\bestimated\b` before `\bported\b` → no PORTED header contains "estimated".
- **F-5** Check T reads comments as claims → the wage headers say DERIVED AND DEFERRED, never landed.
- **F-6** a report read immediately after a run can be a stale complete copy OR a partial one → check
  the line count has settled and cross-check headline numbers against the run log.
- **F-7** MATLAB teardown segfault → judge by tokens; `nohup … &` + `until ! pgrep -x MATLAB`.
- **F-8** the CHAIN is the unit of re-run.
- **F-9 (NEW to this rule)** the wage `parameter-values.inc` and the three joint `.mod` files are
  inside `p55_code.patch` at PORTED wage values. They are GENERATED and the chain overwrites them;
  but until the chain runs, the tree carries ported wage numbers in generated files. **Nothing is
  read, measured or exported before the chain has re-generated them**, and the wage
  `parameter-values.inc` is verified native (`au_w_pac_L1 ≈ −0.0005`) before any downstream job.

---

## §6 WHAT THIS RULE DOES **NOT** DO

- It does **not** touch `equivalence_ledger.txt`. The driver's §5 open ask on C-3 stands.
- It does **not** widen a wall, move a band, license a sign, re-open a closed item, edit or re-run
  production, or commit anything.
- It does **not** apply `p54_code.patch` (row 2) and does **not** port any wage coefficient (row 4).
- It does **not** ship any rung of §3a's ladder.
