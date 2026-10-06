# DECISION RULE P55 — PORT ROW #1 (RE-ORDER RULE R1): the NOMINAL BLOCK, pQ + WAGES

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: fd1ba3158293ea70de260c09a5f3b1e51848f4df (VERIFIED = `git hash-object dd_twin/model/consumption_joint.mod` AND = twin_model_object.json's stamp.mod_sha1, at session start) | repo-head: 2013b0c3 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 -->

**PRE-REGISTERED BEFORE ANY EDIT OR RUN.** Driver `research/sessions_archive/NEXT_SESSION_dd_twin_NOMINAL_FIRST.md`
§1 **row 1**, which executes **RE-ORDER RULE R1** (`REORDER_RULE_R1.md`, register §1.-142(3)).
Numbering tracks RUNS: P52, P53, P54 → **P55**.

Standing rulings this rule obeys: §1.-136 FULL FIDELITY FIRST · §1.-140(1) · no sign licensed ·
Check Z is the acceptance wall · comparator bands are WARNINGS, gate walls BLOCK.

---

## §0 BASELINE, VERIFIED BEFORE ANYTHING (driver §2 step 1)

`git hash-object dd_twin/model/consumption_joint.mod` = `fd1ba3158293ea70de260c09a5f3b1e51848f4df`
= `twin_model_object.json`'s `stamp.mod_sha1` ✅ (counts 132 endo / 50 aux / 48 exo / 265 param).
Tree **clean** at `2013b0c3`. `model_facts.py --check`: **FRESH**, `mod_sha1=81152876…` — the
driver's anchor.

| guard | verdict |
|---|---|
| Check W `check_frozen_parity` | **PASS** (11 frozen files, no drift, 11 tokens) |
| Check V `check_provenance` | **PASS** (265 live params, 328 tagged lines, UNTAGGED 0, NC1/NC2 fire) |
| Check T `check_twin_claims` | **PASS** (2 advisory stale pin entries, prunable) |
| Check X `check_twin_structure` | **PASS** (1 adjudicated EXPECTED; `_hat`↔block bijection holds) |
| Check U `check_twin_irf` | **PASS** |
| Check Y `check_twin_alignment` | **PASS** |
| Check Z `check_equivalence` | **FAIL (14 findings)** — the pinned state, not a broken guard |

Live token, byte-identical to the driver's §0:

```
EQUIVALENCE (DIAGNOSTIC): INSIDE 4; NEAR 9; ATTRIBUTED-LEDGER 0; ATTRIBUTED-UNPORTED 93
[mining 1, ib_nm 9, employment 15, housing 5, pQ 4, wages 5, exports 11, imports 10,
fiscal 10, policy 13, financial 8, consumption-remainder 2]; NULL 18; DEFECT 14
```

---

## §1 THE OBJECT — derived from the compiled model, term by term

### §1.1 What "the pQ companion" already is — a scope correction, stated before the run

The driver's row 1 says *"pQ companion (Design II) + host speeds …"*. Read against the compiled
twin: **the pQ companion is already Design II and already carries every one of production's live
target loadings**, at §1.-97/-98:

| production `piQ_hat` leg (`au_pac.mod:2121`) | twin weight | value | bridge |
|---|---|---|---|
| `a_pQ_w` 0.4367 on `pi_w_gap(-1)` | `a_pQ_w_w` on `AU_PIW_GAP` | +0.004367 | `/100` percent→log-level |
| `a_pQ_i` −0.021 on `i_gap(-1)` | `a_pQ_i_w` on `AU_I_GAP` | −0.00021 | `/100` |
| `a_pQ_y` 0.043 on `yhat_nm_dem(-1)/w_qn_nm` | `a_pQ_y_w` on `AU_Y_GAP` | +0.000737564 | `/w_qn_nm/100` |
| `a_pQ_pi` 0.007 on `pi_au_gap(-1)` | `a_pQ_pi_w` on `AU_PI_GAP` | +7.0e-05 | `/100` |
| `a_pQ_u` −0.021 on `u_gap(-1)` | `a_pQ_u_w` on `AU_U_GAP` | −2.1e-06 | `*0.01/100` (two bridges) |
| `a_pQ_GST` 0.05 on `tau_GST_gap(-1)` | — | — | **not constructible** (S-3(c)) |

All five are DERIVED in `blocks/prices.m:19-25` from `model_object.json`, never typed. **So row 1's
companion half is already paid**, and what P55 adds is the **HOST**: production's speeds and cost
legs, which have never been ported. This is stated here so that "companion + speeds" is not read
afterwards as a promise this rule broke.

Porting *production's own 23-state belief companion* is a different object — that is the order's
**last** row (`belief architecture`), and §1.-97 measured why: every cross-state `h` in the twin is
exactly zero (diagonal companions). Not in scope.

### §1.2 pQ — the HOST, mapped leg by leg

Production (`au_pac.mod:2211`), a PERCENT-class level equation:

```
pQ_level_nm = pQ_level_nm(-1)
            + b0_pQ*(piQ_hat(-1) - pQ_level_nm_cyc(-1))
            + b1_pQ*(pQ_level_nm_cyc(-1) - pQ_level_nm_cyc(-2))
            + pac_expectation_pac_pQ_nm
            + (yhat_nm_dem/w_qn_nm)*b2_pQ
            + gamma_ulc_nm*(dln_ulc - pibar_au)      // dln_ulc = pi_w - dln_prod   (:2679)
            + gamma_uck_nm*dln_uc_k                  // dln_uc_k = uc_k - uc_k(-1)  (:2786)
            + theta_rer*(pcm_aud_level(-1) - pQ_level_nm_cyc(-1))
            + theta_cost*pcost_nm_rel(-1)            // theta_cost = 0, CLOSED
            + eps_pQ_nm + pi_ss_au;
```

Twin (`blocks/prices.mod:349`), a FRACTION-class log-difference equation. Both sides of every
coefficient are dimensionless where the regressor's unit class matches the host's, so the speed and
lag coefficients port **1 : 1**; the cost legs whose regressor is PERCENT class carry a visible
`/100`.

| # | production | value | twin parameter | ported value | derivation |
|---|---|---|---|---|---|
| 1 | `b0_pQ` | 0.2577 | `au_ecm_pac_pq` | **+0.2577** | 1:1 (both EC gaps are own-unit) |
| 2 | `b1_pQ` | 0.3037 | `au_pq_pac_L1` | **+0.3037** | 1:1 (lagged own inflation) |
| 3 | `b2_pQ` | −0.076 | `au_pq_ygap_sr` **(NEW)** on `AU_Y_GAP` | **−0.001303602058319039** | `b2_pQ/w_qn_nm/100` — the SAME two bridges `a_pQ_y_w` already carries |
| 4 | `gamma_ulc_nm` | 0.3488 | `au_pq_ulc_sr`, **on a corrected regressor** | **+0.3488** | see §1.3 |
| 5 | `gamma_uck_nm` | 0.1878 | `au_pq_uck_sr` **(NEW)** on `diff(AU_RKB_GAP)` | **+0.001878** | `gamma_uck_nm/100` (%/q → fraction) |
| 6 | `theta_rer` | 0.0067 | — | — | **S-3(b)**, §4 |
| 7 | `rho_pQ_aux` | 0.334 | — | — | **S-3(a)**, §4 |
| 8 | `theta_cost` | 0 | — | — | CLOSED (register §5); nothing to port |
| 9 | `a_pQ_GST` | 0.05 | — | — | **S-3(c)**, §4 — already a disclosed absence |

**Why #5 loads `AU_RKB_GAP` and not something new.** `AU_RKB_GAP` is the twin's *declared* user-cost
carrier — `build_dbase.m:29,145` builds it as the **real 10y rate, PERCENT PER QUARTER, demeaned**,
and `business_inv.mod:136` already loads it as production's `rKB_hat` analogue. Production's `uc_k`
(`:2774`) is `(wacc − pibar_au) + 100·delta_k − (1−delta_k)·cg_k + …`, also a real rate in %/q.
`dln_uc_k` is its first difference; `diff(AU_RKB_GAP)` is the twin's. **The proxy is PARTIAL and it
is disclosed**: the twin's carrier has the 10y real-rate component and *not* the corporate spreads,
depreciation, capital-gains or CIT components. That is `build_dbase.m:33-35`'s own standing
disclosure, inherited here rather than newly incurred. Mean-zero by construction, so it carries no
P53 cold-init kick.

### §1.3 The `gamma_ulc_nm` leg is a REGRESSOR correction, not only a coefficient — stated first

The twin's native leg is `au_pq_ulc_sr*diff(log(AU_COE/AU_YER))` — **actual nominal ULC growth, not
demeaned**. Production's is `gamma_ulc_nm*(dln_ulc − pibar_au)`, explicitly netting the inflation
anchor. Setting the coefficient to 0.3488 **without** the demeaning would inject
`0.3488 × E[dln_ulc] ≈ 0.3488 × 0.006 ≈ +0.21 %/q` of permanent extra inflation — a growth-neutrality
break, not a port. So the regressor becomes production's object:

```
+ au_pq_ulc_sr*diff(log(AU_COE/AU_YER))
- au_pq_ulc_sr*AU_PIBAR/100
```

Written as **two additive regressors sharing one parameter**, never as one bracketed regressor:
`prices.mod:335-346` records a measured preprocessor **hard abort** when a single PAC-host regressor
combines two unary-op terms with `+`/`−` (§1.-73, met four times). `AU_PIBAR` is already `varexo` in
`prices.mod` (the `AU_PIW_LIVE` law reads it) and endogenous in the joint (policy block), so no
declaration and no auxiliary is added by this leg. `/100` is the percent→fraction bridge, visible.

### §1.4 wages — DERIVE THE OBJECT (driver §1a's ⚠⚠), and here is the derivation

Production's wage block is a **Phillips curve** (`au_pac.mod:2705`), the twin's a **PAC** block.
The ledger's *"speeds-only port"* is a mapping claim; this is the map, read off the compiled model.

```
pi_w = lambda_w*pi_w(-1) + gamma_w*pi_c - kappa_w*pv_u_gap
     + (1-lambda_w-gamma_w)*pibar_au + (1-lambda_w)*dln_prod
     + kappa_spill*share_n_m*(100*(dln_ib_m - dln_k_m))
     - lambda_rw*rw_gap(-1) - lambda_rw_lvl*ln_rw_level(-1) + eps_w;
```

**The key identification: production's Phillips curve IS an ECM, and the twin's EC term is exactly
its level leg.** `ln_rw_level = ln_rw_level(-1) + rw_gap` (`:3194`), `rw_gap = pi_w − piQ_dom −
dln_prod` (`:3191`) — so `ln_rw_level` is the log real product wage net of productivity, in PERCENT.
The twin's EC regressor is

```
AU_W_O(-1) - log(AU_W(-1))  =  const + log(AU_PQ(-2)) + AU_PROD_TR(-2) - log(AU_W(-1))
                            =  -(log real wage - trend productivity) + const
                            =  -ln_rw_level  (up to the level constant, in LOG units)
```

so `au_ecm_pac_w` and `lambda_rw_lvl` load the **same object with the same sign**, and both
equations' outputs are their own unit class. **1 : 1.**

| # | production | value | twin parameter | ported value | derivation |
|---|---|---|---|---|---|
| 1 | `lambda_rw_lvl` | 0.055 | `au_ecm_pac_w` | **+0.055** | 1:1 — the real-wage LEVEL error correction (CLOSED item, register §5: port it, do not re-litigate) |
| 2 | `lambda_w` | 0.4979 | `au_w_pac_L1` | **+0.4979** | 1:1 — lagged own wage inflation |
| 3 | `(1 − lambda_w)` | 0.5021 | `au_w_prod_sr` | **+0.5021** | 1:1 — the short-run productivity leg; production writes the restriction, the twin inherits it |
| 4 | `kappa_w` | 289.8781 | `au_w_slack` | **−0.00183405663053253** | see below |
| 5 | `gamma_w` | 0 | — | — | DEAD in production; nothing to port (the twin already has no such leg) |
| 6 | `(1−lambda_w−gamma_w)·pibar_au` | 0.5021 | — | — | **encoding difference, not a missing leg**: the dd form carries the anchor through the target's drift + the minted GN correction, not as a host term. Adding one would double-count. [stated] |
| 7 | `lambda_rw` | 0.03 | — | — | **S-3(e)**, §4 |
| 8 | `kappa_spill·share_n_m` | 0.007816 | — | — | **S-3(d)**, §4 |

**#4 — `kappa_w` IS derivable, and `wages.mod:21-29`'s standing claim that it is not must be
withdrawn.** That claim (*"production loads a PV of the gap and the twin loads the gap itself …
289.8781 is not a number the twin may borrow"*) is right about the RAW number and wrong about the
MAP. `pv_u_gap` is a **linear belief-VAR literal** (`au_pac.mod:2691`), so the wage response to the
belief companion's own unemployment state is read straight off it:

```
pv_u_gap  =  … + 0.063269927274*b_u_gap(-1) + …        (au_pac.mod:2691)
pi_w response to b_u_gap  =  -kappa_w * 0.063269927274        [%/q per FRACTION]
per 1 pp                  =  -289.8781 * 0.063269927274 * 0.01 = -0.183406 %/q
twin (fraction/q, AU_U_GAP in pp): au_w_slack = that / 100    = -0.00183405663053253
```

i.e. `au_w_slack = −kappa_w · pv_coef(b_u_gap) · 1e-4`, **two visible bridges** (fraction→pp, then
percent→fraction) — the `a_pQ_u_w` pattern exactly. ⚠ **Disclosed limit:** the port carries the
**own-state** PV coefficient only. `pv_u_gap`'s other eleven belief-state loadings (largest
`b_yhat_nm` −0.016876) are the unported belief architecture, the order's last row; and `b_u_gap`
(`:2106`) is the belief companion's Okun combination, not the realised `u_gap`. Both recorded, not
licensed. ⭑ The derived value is **17 % from the native estimate** (−0.001834 vs −0.002220), same
sign, same order — which is evidence the map is the right one, and is reported as a comparator, not
used as a wall.

### §1.5 Also in scope (hygiene) — pre-registered so it is not a surprise in the diff

1. **The §3 F-1 self-erasing archive, fixed in BOTH blocks this rule touches.** `prices.m` and
   `wages.m` re-run their native OLS/NLS every cycle (they already do — that is what
   `pac.estimate.nls` is) and print the natives under a header containing the word **`comparator`**,
   which `check_provenance.py`'s `HEADER_RULES` classifies to `None`. The ported values move to a
   `PORTED (READ from …)` section. P54's `blocks/policy.m` is the worked pattern.
2. ⚠ **`blocks/wages.m:48` reads `au_ecm_pac_pq` by PARSING `prices_block_report.txt`**
   (`pval_block`, first `name\s*=\s*[-+]number` match) — the §3 `financial.m:41` trap, second
   instance, found by this rule and recorded. The re-laid-out prices report keeps the **ported**
   `au_ecm_pac_pq = +…` as the first `=`-form occurrence and prints the native comparator **without
   an `=`**, exactly as P54 did for `au_taylor_rho`. Verified by the report's own PORT-LANDED line
   and by the wage report's loop line agreeing with `pval`.
3. **The driver's §5 queued items land in this cycle** (they were inside `p54_code.patch` and were
   restored away): `parity/monetary_irf.m:460`'s stale `production b2_c = −0.0137` bullet (live
   **0**, CLOSED NEG 2026-08-18, `au_pac.mod:3925`) and the bullet below it claiming the Taylor
   rule's *"free estimates land on production's"*. Named tokens in the register entry.
4. `blocks/consumption.m`'s self-erasing native archive (driver §5, one line) — **also fixed here**,
   under the same `comparator` header rule. No number moves (its ARCHIVED and PORTED values
   coincide today, which is the only reason it is inert).
5. `prices.m:189-190` and `wages.m:105-107` hardcode production's comparator values (`+0.2577`,
   `+0.3037`, `+0.4979`, `+0.0550`) as typed literals. They become `pprod(...)` reads — the same
   §1.-97 argument that made the target weights READ. Numerically a no-op today.

---

## §2 PREDICTIONS — scored after the run, not adjusted before it

- **P55-A (the pQ ratchet, the one this row owns).** All four `pQ`-attributed legs are
  `cpi_inflation_qtr_pp`, and every one misses tiers **2 and 3** in the *same direction*: the twin's
  inflation peak arrives **23–38 quarters late** (cert @Q1/@Q9/@Q5/@Q1 vs twin @Q29/@Q47/@Q28/@Q28)
  and is **1.8×–10× too small** (log-ratios −0.676, −1.763, −0.561, −2.301). A 5.26× faster error
  correction (`0.0491 → 0.2577`) cuts the price-gap half-life from ≈13.8q to ≈2.3q, which moves both
  misses the right way at once. **Predicted `pQ` 4 → 0–2.** This is the row's headline and it is
  falsifiable.
- **P55-B (the wages ratchet — the honest one).** All five `wages`-attributed legs are
  `consumption_pct`, i.e. they are the wage block reaching consumption through
  `AU_HH_DIR = AU_COE/AU_PQ`. Their misses are **twin-too-BIG** (+2.603, +0.134, +0.764, +0.304,
  +0.472) and phase-late. The consumption income OBJECT is **row 3's** DEFECT, not this one's, and
  P52 measured that it dominates these legs. **Predicted `wages` 5 → 5 ± 2, not 5 → low.** Recorded
  now so a flat wages ratchet is not re-discovered later as a failure.
- **P55-C (R1's own pre-registered prediction, inherited and to be SCORED).** Once row 1 lands,
  re-applying `p54_code.patch` returns PF PHASE-2's terminal fixed point **inside 1e-10**. ⛔ P55
  does **not** apply that patch — it is row 2 — so this rule scores only the **precondition**: PF
  PHASE-2's terminal fixed point on the ported price block, all-native policy. Baseline **2.633e-11**.
  Predicted: **PASS**, and *no direction is predicted for the number itself* — `au_ecm_pac_pq`
  0.0491 → 0.2577 is a 5.26× faster correction on the D3 near-unit-root loop, so it may improve the
  conditioning or cost it. Read the PF walls **first** (R1 §3's ⚠).
- **P55-D (WALL 6 — predicted from perceived persistence BEFORE running, driver §1a).** WALL 6 is a
  contribution test on the **companion's minted h-vectors**, and every perceived law in this port's
  two companions (`au_pq_o_ar_L1`, `au_piw_ar_L1`, `au_i_gap_ar_L1`, `au_ygap_ar_L1`,
  `au_pq_pigap_ar_L1`, `au_pq_ugap_ar_L1`, `au_w_o_ar_L1`) is estimated **from data** and is
  untouched by a HOST port. The new `AU_RKB_GAP` leg is a HOST regressor, not a component, so it
  mints no `h`. **Predicted: WALL 6 verdict IDENTICAL, including the marginal `prices` component6
  (`a_pQ_u`) row.** Perceived persistences all sit well below §1.-99's ≈0.98 ceiling
  (highest is `au_i_gap_ar_L1`, an estimated rate-gap AR). If WALL 6 moves, the prediction is wrong
  and that is a measurement about the mint, not a licence.
- **P55-E (tokens).** Retained: `PILOT GATE: ALL PASS`, `PARITY 2 … ALL WALLS PASS`,
  `PARITY 3 … WALLS PASS`, `CUTOVER … ALL WALLS PASS`, PF PHASE-0 `PASS`, PF PHASE-2 `PASS`,
  PF PARITY, PF E2/E3, PF GATES, `DESIGN II MINT: ALL PASS`, `STEP 5: ALL PASS`,
  `PAC HOST PROBE: REPRODUCED`, RB3A `KILL at K0`. May move in their counts: PARITY 1, SHOCK
  BATTERY, PHASE ATTRIBUTION. Two block tokens change: `PRICES BLOCK: ESTIMATED` → **`PRICES BLOCK:
  PORTED`** and `WAGES BLOCK: ESTIMATED` → **`WAGES BLOCK: PORTED`** (consumption's `PORTED +
  MINTED` and P54's policy precedent); `run_pilot.m`'s documented token list is updated with both.
- **P55-F (dims + provenance).** ONE new auxiliary — `diff(AU_RKB_GAP)`, unlagged, so it adds one
  `AUX_DIFF_n` and not two (driver §3: predict from the ENCODING). TWO new parameters
  (`au_pq_ygap_sr`, `au_pq_uck_sr`). No new exogenous, no new residual. **Predicted twin dims
  132 → 133 endo, 50 → 51 aux, 48 exo unchanged, 265 → 267 param.** Check V: `au_ecm_pac_pq`,
  `au_pq_pac_L1`, `au_pq_ulc_sr`, `au_ecm_pac_w`, `au_w_pac_L1`, `au_w_prod_sr`, `au_w_slack`
  reclassify ESTIMATED → **PORTED**; `au_pq_ygap_sr`, `au_pq_uck_sr` are new and tagged **PORTED**;
  no OPEN, no UNTAGGED, no value mismatch. Check U reads S02's numbers.
- **P55-G (the knock-on I must not be surprised by).** `blocks/wages.m:48` derives the real-wage-gap
  root from BOTH ECs: `1 − (au_ecm_pac_w + au_ecm_pac_pq)` moves **0.8847 → 0.6873** — still inside
  the unit circle, and *faster*, which is the direction that helps D3. Reported, not walled.
  The nominal LEVEL unit root (§1.-74's disclosed D3) is **unchanged** by this port; no wall may be
  written as if it were paid.
- **P55-H (PARITY 2 T7, named because it is the wall most likely to move).** The port cuts the price
  block's steady-state EC gap by 5.26×, which is a LEVEL shift in the twin's baseline `AU_PQ` path.
  T7 is the §1.-104 LEVEL wall, paid at §1.-118. **Predicted: T7 stays inside.** If it does not,
  that is K1 — stop and diagnose, never widen.

---

## §3 KILL CLAUSES — symptom only, no wall touched, no band moved

- **K1.** Any TIER-1 wall fails (PILOT GATE; PARITY 2 T1–T7; PARITY 3; CUTOVER; PF PHASE-0/2 and the
  three PF exhibits) → **stop, diagnose, preserve**. No wall widened in either direction.
- **K2.** A nominal path breaches SANE/nominal bounds, or reversion fails → stop and diagnose.
  ⚠ This is the clause a 5.26× faster nominal EC on the D3 loop is most likely to trip.
- **K3 — P52's, with P54's pre-registered accounting definition, unchanged and inherited verbatim.**
  The port is KILLED if **either**
  (i) the run creates **any DEFECT not on `equivalence_pin.txt`**, or
  (ii) any block's `ATTRIBUTED(unported:<block>)` count exceeds
  `pin(<block>) + (number of that block's pinned DEFECT lines this run retires)`.
  ⚠ **For P55 the second term is ZERO for every block**: none of the fourteen pinned DEFECTs is
  attributed to `pQ` or `wages`. So clause (ii) reduces to *no block's unported count may rise above
  its pin*. Stated now, before the run, so the allowance is not argued for afterwards.
  **No leg may newly become unported, and the PIN MOVES DOWNWARD ONLY** — a raw count above its pin
  is reported as-is, never written in. Both raw and conserved numbers are reported.
- **K4.** Any token outside P55-E's named set moves → **S-1**.
- **K5.** This row fails twice with different approaches on **its own object** → **S-4**, a ruling.
  (R1's clause: a kill caused by an input block since ported is a different run.)
- **K6.** A newly-declared regressor's dbase mean exceeds 1e-3 in its own units where the
  construction claims mean-zero (P53's kill class). `AU_RKB_GAP` is demeaned in `build_dbase.m:145`;
  asserted in `prices.m` before the run, not assumed.

### §3a THE DIAGNOSTIC LADDER, pre-registered so a kill is ISOLABLE without a second full pass

P54's kill was worth a re-order only because a probe isolated the leg. If P55 is killed at K1 or K2,
the diagnosis runs **`pf_phase2_probe` on this ladder**, in this order, and nothing else:

| rung | configuration | what it isolates |
|---|---|---|
| L0 | baseline, all native (the sealed record) | the reference, 2.633e-11 |
| L1 | `au_ecm_pac_pq` ported ALONE | the D3 EC speed — R1's named suspect |
| L2 | L1 + `au_pq_pac_L1` | the own-inflation lag |
| L3 | L2 + the `gamma_ulc_nm` leg (coefficient **and** the `−AU_PIBAR/100` regressor correction) | the cost pass-through |
| L4 | L3 + `au_pq_ygap_sr` + `au_pq_uck_sr` | the two NEW host legs |
| L5 | L4 + the four wage speeds (= P55) | the wage side |

⚠⚠⚠ **The probe MUST edit BOTH sources** — `simulation/estimation/*/parameter-values.inc` *and*
`dd_twin/model/consumption_joint.mod` — because `pf_phase2_probe:87` → `build_joint_mce()`
transforms the joint and never reads the estimation folder (driver §3, P54's silent no-op).
**A result identical in the 4th significant figure is a broken probe, never a finding.**

⛔ **No rung of this ladder is a shippable configuration.** It is a diagnostic, exactly as probe A2
was, and R1 §3's refusal generalises: a half-port that passes because the other half was left native
is neither model's block. Written here so nobody reaches for it afterwards.

---

## §4 S-3 ITEMS — sized and recorded, per non-negotiable 5; the row moves on

Each of these needs **new economics or a new encoding**, not a coefficient. None is silently dropped.

- **S-3(a) `rho_pQ_aux` = 0.334 — production's target is an AR(1); Design II's composite is not.**
  Production's `piQ_hat` accumulates its gap drivers at ρ = 0.334, so its LONG-RUN response to a
  sustained gap is **1/(1−0.334) = 1.5015×** its impact response. The twin's `AU_PQ_TARGET` is
  contemporaneous in its five gap members, so **the twin's target gap response is 1.5015× too small
  in the long run** — that is the size. Porting it means introducing a single composite gap member
  `AU_PIQ_HAT` with its own AR law, collapsing the six-component composite to two; that re-opens
  §1.-98's WALL 6 adjudication of `a_pQ_u` and changes what every `h` is minted from. **Out of scope
  for a speeds row; recorded as the pQ block's largest remaining unported item.**
- **S-3(b) `theta_rer` = 0.0067 — no de-drifted price level exists in the twin.** Production loads
  `(pcm_aud_level(-1) − pQ_level_nm_cyc(-1))`, both DE-DRIFTED percent levels. The twin's
  `AU_PCOM_L` is a driftless random walk (`mining/model.inc:11`) and `log(AU_PQ)` **trends at
  `pi_ss_au`**, so `AU_PCOM_L − log(AU_PQ)` is I(1) with drift: wiring it would route a trending
  object into a gap — the §1.-63 / commodity-trend-rearchitecture class, the one thing this repo has
  ruled it never does. Size: 0.0067 per unit log gap, i.e. an EC toward the AUD commodity price with
  a ≈103-quarter half-life. **Needs a de-drifted twin VA-price companion; recorded.**
- **S-3(c) `a_pQ_GST` = 0.05 — not constructible.** No GST or tax-rate series in
  `data/manual_data_quarterly.csv` or `dd_twin/data/build_dbase.m` (both re-checked at §1.-73).
  Unchanged disclosed absence, the `a_ih_ph`/`a_ih_pnew` class. **Do not invent a proxy.**
- **S-3(d) `kappa_spill·share_n_m` = 0.3908 × 0.02 = 0.007816** on `100·(dln_ib_m − dln_k_m)` — the
  mining build-phase wage spillover. The twin has `AU_IB_M` but **no mining capital stock**, so the
  regressor cannot be formed. Size: 0.007816, production's own comment calls it *"~0"*. Recorded.
- **S-3(e) `lambda_rw` = 0.03** on `rw_gap(-1)` — the *derivative* of the EC term the twin already
  carries (`rw_gap(-1) = ln_rw_level(-1) − ln_rw_level(-2)`). Two candidate encodings exist, and
  both are object changes rather than coefficient moves: (i) three inline lagged `diff` regressors,
  two of them new auxiliaries, against the §1.-73 preprocessor trap; (ii) `AU_W_O`/`AU_W` at lags 1
  and 2, which is auxiliary-cheap but has a **one-quarter timing offset** against production's
  because the twin's target reads prices at `(-1)`. Size: 0.03 on a quarterly growth gap, ≈ half
  `lambda_rw_lvl` and applied to a first difference rather than a level, so its damping contribution
  is far smaller. Its sign is the **damping** direction, so its absence leaves the twin's nominal
  loop marginally *less* damped than production's — stated because it is the direction that hurts.
  **Recorded, with both encodings written down, for the wage block's next pass.**

---

## §5 THE TRAPS THIS ROW WALKS INTO — named before the run

- **F-1 ⚠⚠⚠ TWO unary-op terms in ONE PAC-host regressor is a measured HARD ABORT** of the
  preprocessor (`prices.mod:335-346`, §1.-73, met four times). The `gamma_ulc_nm` demeaning is
  therefore written as **two additive regressors sharing one parameter**, never as
  `au_pq_ulc_sr*(diff(log(AU_COE/AU_YER)) − AU_PIBAR/100)`.
- **F-2 ⚠⚠ The P48 ARCHIVED-NATIVE template self-erases and FAILS Check V.** Both blocks this rule
  touches use the `comparator`-header re-run pattern instead (§1.5.1). The consumption instance is
  fixed in the same cycle.
- **F-3 ⚠⚠ `wages.m:48` re-points a LIVE coefficient by parsing `prices_block_report.txt`.** The
  ported value must remain the FIRST `au_ecm_pac_pq\s*=\s*[-+]number` match in that file (§1.5.2).
- **F-4 ⚠ Check V's classifier takes the section header and matches `\bestimated\b` BEFORE
  `\bported\b`.** No PORTED header may contain the word "estimated".
- **F-5 ⚠⚠ Check T reads `.mod`/`.m` COMMENTS as falsifiable claims.** `wages.mod:21-29`'s
  *"ESTIMATED, not ported … 289.8781 is not a number the twin may borrow"* and `wages.m:76-79`'s
  copy of it go FALSE the moment `au_w_slack` is ported. Both are rewritten with the §1.4 derivation
  and its disclosed limit. Same for `prices.mod:48-50`'s *"the analogue of the estimated
  au_pq_ulc_sr leg"*.
- **F-6 ⚠ A report read immediately after a run can be a COMPLETE, STALE pre-run copy** (driver §3).
  Every headline number in the findings is cross-checked against the run log, not only the report.
- **F-7 ⚠ MATLAB exit 137 / "fatal error" at teardown is the known segfault** (§1.-66) — judge by
  report tokens only. Each run is 6–10 min, they cannot overlap, and the foreground cap is 10 min:
  every runner launches with `nohup … &` and is waited on with
  `until ! pgrep -f <runner>; do sleep 20; done`.
- **F-8 ⚠ The CHAIN is the unit of re-run, never a block driver.** `financial.m` runs *before*
  prices and `wages.m` reads the prices report; `build_joint` reads every cherrypicked block.

---

## §6 WHAT THIS RULE DOES **NOT** DO

- It does **not** touch `equivalence_ledger.txt`. The driver's §5 open ask stands: `UP-policy`'s and
  `UP-policy-pibar`'s C-3 premise is FALSE against the compiled model (§1.-142(4)), withdrawing the
  licence makes Check Z **stricter**, and the ledger is RULED — the edit is the principal's.
- It does **not** widen a wall, move a band, license a sign, re-open a closed item, edit or re-run
  production, or commit anything.
- It does **not** apply `p54_code.patch`. Policy is row 2.
- It does **not** ship any rung of §3a's ladder.
