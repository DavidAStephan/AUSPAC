# FINDINGS P56 — pQ ALONE (row 1 under RE-ORDER RULE R2): every chain and PF wall GREEN, ⛔ **KILLED AT K3 BY CHECK Z** — and the ladder decomposes the kill into TWO named mechanisms, both of which are OTHER ROWS' objects

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1 (baseline, restored): fd1ba3158293ea70de260c09a5f3b1e51848f4df | twin-mod-sha1 (P56 as shipped): 06b9c822c00f8069ba3367499f0c4c3b12b7ac6f | repo-head: d1e7a1f3 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-24 -->

Rule: `DECISION_RULE_P56.md` (pre-registered, **not edited after the run**). Probe: `PROBE_P56A.md`
(written after the kill and before any rung; one amendment, N5, written before the rungs it governs).
Evidence: `p56_killed/` (the chain's reports, all five PF reports, RB3A, shock battery, phase
attribution, the equivalence report and every rung's report + legs CSV, the live parameter files, the
exported twin object, every run log, the rung scripts and `parse_equiv.py`) and `p56_code.patch`.

**`dd_twin/` and `documentation/` are RESTORED to HEAD `d1e7a1f3`** — `git hash-object
dd_twin/model/consumption_joint.mod` = `fd1ba315…` = the twin object's `stamp.mod_sha1`; Checks
W/V/T/X/U/Y **PASS**, Check Z **FAIL at its pinned 14**, byte-for-byte the state at session start.
`p56_code.patch` **applies forward** (verified). The frozen record was **never unsealed** — the
equivalence battery is upstream of the seal step in the driver's order, so nothing sealed moved.
Production untouched and not re-run. **Nothing committed.**

---

## §1 THE HEADLINE

The price host landed exactly (`PORT LANDED : true`, five values to 1e-12), the wage block stayed
native with its map printed as a comparator (`CONTROL — the derived map below was NOT applied : true`,
`WAGES BLOCK: ESTIMATED`), and the port **kept every wall in the chain AND the PF battery** — the
first time in this driver's four runs that PF PHASE-2 passed on a ported nominal block:

| stage | token | number |
|---|---|---|
| PILOT GATE | `ALL PASS` (WALL 6 + negative control) | — |
| PARITY 1 | `TIER 1 STRUCTURAL PASS; TIER 2 PHASE MISS; 7 of 7 …` | inflation peak **−0.0719 %/q @Q19** (cert −0.0748 @Q5) = **96.1 %** of certified |
| PARITY 2 | `ALL WALLS PASS` | T7 **−0.00416** (wall 0.01) |
| PARITY 3 / CUTOVER / PAC HOST / MINT / STEP 5 | all as sealed | — |
| PF PHASE-0 | `PASS` | — |
| **PF PHASE-2** | **`PASS`** | seed relres 5.294e-16; **terminal fixed point 2.766e-11** (wall 1e-10; sealed 2.633e-11) |
| PF PARITY / E2-E3 / GATES | as sealed | — |
| RB3A | `KILL at K0` (as sealed) | — |

Then **K3(i) fired on Check Z**:

```
sealed:  INSIDE 4; NEAR 9; UNPORTED 93 [… pQ 4, wages 5, exports 11, … consumption-remainder 2]; DEFECT 14
P56:     INSIDE 5; NEAR 8; UNPORTED 89 [… pQ 3, wages 4, exports 12, housing 4, (consumption-remainder 0)]; DEFECT 17
```

**Four DEFECTs not on the pin** (K3(i)) and **`exports` 11 → 12** (K3(ii)), against real gains: one
pinned DEFECT retired (`eps_ustar/imports_pct`), `eps_pop_bar/consumption_pct` moved to **INSIDE**,
`pQ` 4 → 3, `wages` 5 → 4, `housing` 5 → 4, `consumption-remainder` 2 → 0. Every verdict change,
from the preserved reports (`parse_equiv.py`, HEAD → P56):

| shock / leg | sealed | P56 | twin (sealed → P56) |
|---|---|---|---|
| `eps_s` / consumption_pct | unported:wages | **DEFECT** | −3.989 @Q23 → **+3.117 @Q45** (cert −0.295 @Q6) |
| `eps_pibar_au` / cpi_inflation_qtr_pp | unported:pQ | **DEFECT** | +0.0218 @Q47 → **−0.108 @Q2** (cert +0.127 @Q9) |
| `eps_wdr` / consumption_pct | unported:consumption-remainder | **DEFECT** | +0.049 @Q27 → **−0.063 @Q17** (cert +0.202 Q200) |
| `eps_wdr` / dwelling_investment_pct | unported:housing | **DEFECT** | −0.159 @Q52 → **+0.145 @Q8** (cert −0.017 @Q53) |
| `eps_ustar` / imports_pct | DEFECT (pinned) | unported:imports | −0.566 @Q19 → +0.553 @Q48 (cert +0.722 @Q13) — **retired** |
| `eps_pop_bar` / consumption_pct | unported:consumption-remainder · NEAR | **INSIDE** | +0.899 @Q57 → +1.055 @Q38 |
| `eps_pop_bar` / gdp_pct | unported:imports · NEAR | unported:exports · NEAR | the decomposition re-ranked its largest miss — this is the whole `exports` 11 → 12, not a new miss |
| `eps_c` / cpi_inflation_qtr_pp | CERT-NEGLIGIBLE | CERT-NEGLIGIBLE ⛔ ESCALATED | +0.036 @Q13 → −0.185 @Q1 — a demand boom now LOWERS twin inflation on impact: the ported `b2_pQ` = −0.076 gap leg, which production's own comment calls wrong-signed and insignificant; FULL FIDELITY ports it. Not a DEFECT (cert-negligible); recorded |
| (5 more) | NEAR flag moved without a class change | | employment ×3, ib_nm ×1 |

### Scored against the rule's own predictions

| | prediction | outcome |
|---|---|---|
| **P56-A** (`pQ` 4 → 0–2) | | ⛔ **MISSED: 4 → 3.** The four `pQ` legs moved the predicted way on phase AND magnitude (e.g. `eps_i`: −0.0427 @Q28 → −0.0719 @Q19; `eps_pibar_au`: +0.0218 @Q47 → … but its SIGN flipped, see §2) — one crossed into NEAR/INSIDE, one crossed into DEFECT. |
| **P56-B** (`wages` 5 → 5 ± 1) | | ✅ 5 → 4, inside the band; and, as the rule said, not credited to this row. |
| **P56-C** (PF PHASE-2 PASS, no number) | | ✅ **PASS at 2.766e-11.** ⭑ The number is a NEW measurement: L4 read 4.425e-16 with the wage h/GN at ported-speed values; P56 with the wage block fully native reads 2.766e-11 — the sealed class. PHASE-2 reads no h, but its seed and terminal paths come from PHASE-0's PF solve, which does; the wage GN (0.0547 vs 0.2202) reaches PHASE-2 that way [inferred]. |
| **P56-D** (WALL 6 verdict identical; `prices` rows reproduce P55's numbers; wage rows native) | | ✅ **EXACT.** dd reference 1.410e-04, `component6 (a_pQ_u_w)` ratio 2.093e-03, every prices row to reporting precision = P55's; wage GN 0.2201950126672036 = native. §1.-143(5)'s account of the mint is confirmed by prediction. |
| **P56-E** (tokens) | | ✅ every named token retained; `PRICES BLOCK: PORTED`, `WAGES BLOCK: ESTIMATED`. Moved-in-count: PARITY 1 (unchanged token), SHOCK BATTERY sign 10 → **13** misses, phase 70 → 71, PHASE ATTRIBUTION 20/25 localised. |
| **P56-F** (133 / 82 / 51 / 48 / 267) | | ✅ exact (`export_twin_model_object`: endo 133, aux 51, exo 48, param 267). |
| **P56-G** (real-wage root 0.67608) | | ✅ 0.676077. |
| **P56-H** (T7 inside) | | ✅ −0.00416 (P55 −0.00447, sealed −0.00386). |
| **P56-I** (PARITY 1 vs P55, difference = the wage block) | | measured: inflation peak −0.0978 @Q18 (P55) → **−0.0719 @Q19**; consumption −0.9956 @Q13 → −0.8994 @Q13; `reverts by Q60` stays true; P5q stays Q10. With wages native the monetary inflation response is **96 %** of certified rather than 131 %. |

---

## §2 ⭑⭑⭑ WHAT THE KILL MEASURES — the ladder, and it names TWO mechanisms, each another row's object

`PROBE_P56A.md`, `run_equivalence_battery` on an edited joint (the only source it reads), restored
byte-for-byte after each rung. **N4, the control, reproduces P56 bit-for-bit** — `DEFECT 17`,
`UNPORTED 89`, zero leg changes — so every difference below is the edit and nothing else.

| rung | edit to P56 | DEFECT | verdict changes vs P56 |
|---|---|---|---|
| N1 | the `−AU_PIBAR·au_pq_ulc_sr/100` **netting removed** (0.3488 stays, raw ULC) | **16** | **`eps_pibar_au/cpi` RETIRES** (−0.108 @Q2 → +0.035 @Q34). Nothing else moves. |
| N3 | **EC speed native** (0.2577 → 0.0491), all else P56 | **16** | **`eps_s/consumption` and `eps_wdr/consumption` RETIRE** (+3.117 @Q45 → −3.831 @Q19; −0.063 → +0.019); **`eps_ustar/imports` RETURNS** to DEFECT; `eps_pibar_au/cpi` stays DEFECT. |
| N2 | N1 + `au_pq_ulc_sr` native (−0.0228) | **15** | as N1, **plus the PINNED `eps_g/consumption` DEFECT retires** (+1.217 @Q9 → −1.226 @Q40, cert −0.604 @Q13) |
| N5 | the two NEW legs (`au_pq_ygap_sr`, `au_pq_uck_sr`) zeroed | **17** | **no verdict moves at all** — the two new host legs are inert on every Check Z verdict |
| N4 | none | **17** | none (control) |

**Mechanism 1 — the netting leg is HALF of a cross-block object, and R2's split is what left it half.**
Production's `gamma_ulc_nm·(dln_ulc − pibar_au)` sits beside a wage equation that indexes to
`pibar_au` at `(1 − lambda_w)` = 0.5021: a +1pp anchor step raises `dln_ulc` by ≈0.5pp so the netted
regressor moves ≈ −0.5pp, and the belief companion raises `piQ_hat`. The twin's wage block carries **no
`AU_PIBAR` term** — that is exactly the anchor term R2 moved to row 4 — so the full −0.3488pp reaches
`AU_PQ` on impact with nothing on the wage side against it, and a +1pp target step *lowers* twin
inflation. N1 measures that the netting alone is the whole of that DEFECT. **This is P54's lesson a
third time**: P54 — the policy rule and the price block it reads are one object; P55 — a persistence
coefficient and its anchor complement are one object; **P56 — the price block's `pibar` netting and the
wage block's `pibar` indexation are one object.** The split R2 made along the pQ/wages boundary cuts
through it.

**Mechanism 2 — the EC speed reaches Check Z through the CONSUMPTION INCOME OBJECT (row 3).** With the
price gap correcting 5.26× faster, `AU_PQ` moves early and large on the FX and world-demand shocks,
and the twin's consumption target reads **real labour income `AU_HH_DIR = COE/PQ`** — so consumption
rises +3.1 % on an *appreciation*. Production's live income leg reads de-drifted potential net of
government (§1.-140(3), the `eps_g/consumption` DEFECT, P52's object), which no price path moves like
that. N3 measures that the EC speed alone is the whole of both consumption flips. ⚠ It is also what
**retired** `eps_ustar/imports` — one pinned DEFECT bought with two new ones, the P52 cancelling-errors
class in reverse.

`eps_wdr/dwelling_investment_pct` survives every single-coefficient rung (N1, N3, N5) — it is an
**interaction** of the speed and the cost leg, not isolable to one; recorded as such, not guessed.

⭑ **N2's side result is worth a line of its own:** with the cost leg fully native and the speeds
ported, the PINNED `eps_g/consumption` DEFECT retires. It is **not** a candidate (a half-port, and it
is the coefficient, not P52's object) — but it says the ULC pass-through at 0.3488 is what makes a
government boom raise twin consumption at Q9, which sharpens what row 3 has to carry.

---

## §3 ⚖ WHAT THIS MEASURES FOR THE ORDER — and it is the principal's, because it reverses a split the principal was asked to veto

R2 §3 pre-registered: *"if [PF] fails, that is a NEW measurement about the pQ port"*. PF did not
fail. **Check Z did**, and the ladder says why: **pQ alone cannot land**, because two of its five
coefficients are each one half of an object whose other half lives in another row —
the netting in **row 4** (wages + the anchor) and the EC speed in **row 3** (the consumption income
object). Neither is a defect in the price port; both are the order.

Three readings, stated so the principal can choose rather than inherit one:

- **(a) VETO R2, as R2 §4 wrote it** — row 1 becomes pQ + wages + the anchor in one pass. Mechanism 1
  is then inside the row. Mechanism 2 is not: the consumption flips would recur unless row 3 lands
  first or with it.
- **(b) A THIRD RE-ORDER (R3): consumption income object FIRST, then pQ + wages + anchor as ONE row,
  then policy.** Every measurement points here — P52 measured the income object closing the monetary
  phase (Q10 = Q10) and retiring `eps_g/C`; P53's kill was a cold-init constant, fixed by re-centring;
  N3 says the income object is what pQ's speed needs; N1 says the anchor is what pQ's netting needs;
  R1 says policy needs pQ. **Not enacted here** — it reverses a split the principal has not yet ruled
  on, and the driver's own rule is that a re-order is a RULE named in the register, which this entry
  proposes rather than performs.
- **(c) pQ SPEEDS-ONLY (no cost leg)** — refused in advance: N2/N3 are exactly the half-ports R1 §3
  refuses, and the cost leg is the one thing that moved the inflation magnitude to 96 %.

**What is NOT in question:** the price port itself. The chain, the PF battery (2.766e-11), WALL 6,
T7 and the monetary inflation leg (57 % → 96 % of certified) all say the five coefficients are right
and land cleanly. What failed is landing them **alone**.

---

## §4 THE SMALLER FINDINGS

- ⚠⚠ **`pgrep -x MATLAB` NEVER MATCHES — the process is `MATLAB_maca64`.** The driver's §2 step 4 and
  §3 instruct `until ! pgrep -x MATLAB`, which exits immediately on this machine; a wait-loop built
  on it returns before the run has started. Found on the first launch of this session. Use
  **`pgrep -x MATLAB_maca64`**.
- ⚠ **A probe that re-runs a battery overwrites EVERY file the battery writes, not just the one you
  preserved.** `equivalence_battery` writes `equivalence_legs.csv` beside the report; I preserved the
  report only, then diffed the CSV — and diffed N1, not P56. Caught because the CSV disagreed with the
  preserved report on the leg the probe had just moved. The rung script now preserves both, and the
  preserved *report* is what §1's table is parsed from.
- ⭑ The re-mint order is confirmed by prediction: the `prices` WALL 6 rows reproduce P55's to the
  printed digit while the wage GN reads native — h is a function of the host's own EC speed, exactly
  as §1.-143(5) says.
- The `tot_parking` chain log carries one `Newton failed` + endogenous dump per run (P50, P52, P55,
  P56 alike) — the `T_shk` shocked-horizon probe finding its own limit. Standing, not a finding.
- The three hygiene items (`monetary_irf.m:460` `b2_c` bullet, the Taylor bullet, `consumption.m`'s
  self-erasing archive) landed in-cycle inside `p56_code.patch` and are **RE-QUEUED a fourth time**,
  because the tree was restored.
- `consumption-remainder` reads **0** at P56 (2 → 0: one leg INSIDE, one DEFECT). A block count that
  falls because its legs became DEFECTs is not progress; recorded so the number is not misread.

## §5 WHAT WAS NOT DONE, AND WHY

No wall widened, lowered or re-read; no band moved; no sign licensed; no pin, ledger row or verdict
touched (the pin still reads 14, the ledger's C-3 ask is still the principal's). The frozen record was
**not unsealed** — nothing reached the seal step. Nothing was pinned, lowered or licensed off the
killed run or off any rung. Production was not edited and not re-run. Nothing committed. Row 1 (pQ
under R2) has now failed **once on its own object** — not S-4.
