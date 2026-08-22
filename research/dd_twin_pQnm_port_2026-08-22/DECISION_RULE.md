# DECISION RULE — stage 3, session 3b: the `pQ_nm` (price) state port

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (clean at writing) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**PRE-REGISTERED before any change.** Stage 3's rollout under R-B2 (§1.-89), continuing
§1.-95 (consumption), §1.-96 (`ih`) and this session's `ib_nm` null port. Production untouched;
R6 holds; one change, measured; this file is not edited after — defects go in FINDINGS.

---

## §1 — The precondition, READ FROM THE COMPILED MODEL (never the aux spec — §1.-90/§1.-93)

`au_pac.mod:2121`:

```
piQ_hat = rho_pQ_aux*piQ_hat(-1) + (yhat_nm_dem(-1)/w_qn_nm)*a_pQ_y
        + i_gap(-1)*a_pQ_i + pi_au_gap(-1)*a_pQ_pi + u_gap(-1)*a_pQ_u
        + pi_w_gap(-1)*a_pQ_w + tau_GST_gap(-1)*a_pQ_GST + eps_var_pQ
```

with, from `model_object.json` (exact, not rounded):

| loading | value | twin status |
|---|---|---|
| `a_pQ_w` on `pi_w_gap` | **0.4367** (dominant) | already ported — `AU_PIW_GAP`, `a_pQ_w_w` = 0.004367 |
| `a_pQ_i` on `i_gap` | −0.021 | already ported — `AU_I_GAP`, `a_pQ_i_w` = −0.000210 |
| `a_pQ_y` on `yhat_nm_dem/w_qn_nm` | 0.043 | already ported (§1.-75) — `AU_Y_GAP`, `a_pQ_y_w` |
| **`a_pQ_pi` on `pi_au_gap`** | **0.007** | **THE PORT — newly constructible, see §2** |
| `a_pQ_u` on `u_gap` | −0.021 | **NOT declared, on RECORDED ARITHMETIC** — see §3, re-verified this session rather than inherited |
| `a_pQ_GST` on `tau_GST_gap` | 0.05 | **NOT constructible** — no GST/tax series anywhere in `data/manual_data_quarterly.csv` or `dd_twin/data/build_dbase.m` (both checked). Disclosed absence |

⚠ **`a_pQ_pi` is the one leg the block's own documentation never adjudicated.** `prices.mod`
and `prices_block_report.txt` both LIST it in the precondition table, and the report's
"NOT PORTED" line names "the u_gap, output-gap and GST legs" — `a_pQ_pi` appears in neither
the ported set nor the disclosed-absent set. It is an **undeclared, undisclosed omission**,
not a recorded decision, and that is what this port closes.

⚠ **How it enters: RAW and LAGGED** — `pi_au_gap(-1)*a_pQ_pi`, no `/100` inside the target
expression (unlike `c_hat`, which writes `(pi_au_gap(-1)/100)*a_c_pi`) and **no forward PV
anchor** (unlike `a_c_yh*pv_yh`, `:2140`). The port uses production's raw lagged loading.
Inventing a PV anchor here would be the §1.-90 mirror error (§1.-96).

## §2 — Why it is constructible, and it needs no new state

**`AU_PI_GAP` already exists in the twin and is already endogenous.** Its REALIZED law is
`blocks/policy.mod:123`, `AU_PI_GAP = 100*diff(log(AU_PQ)) - AU_PIBAR + res_AU_PI_GAP`, and
`pilot_gate` **WALL 11** already asserts that `res_AU_PI_GAP` inverts to machine zero
(the §1.-79 nominal-anchor identity wall).

⚠ **So this port adds NO new state and therefore needs NO new identity wall.** The §1.-96
template's step 3 ("a new state gets a new identity WALL") does not apply, and that is stated
here rather than skipped silently: the bridge-vs-model identity this component depends on is
already walled, with its own negative control, and re-asserting it under a new number would be
a duplicate, not a guard. What IS new is a **WALL 6 row** (§4, K4).

Object match, checked: production's `pi_au_gap` = `pi_au − pibar_au` (`:2265`) is CPI inflation
less the anchor, percent/quarter. The twin's `AU_PI_GAP` is the same construction on the twin's
own price host, which **is** the CPI (the block's disclosed object mismatch runs the other way —
production's `pQ_nm` is a VA deflator and the twin's host is CPI — so on the *inflation-gap*
leg the two objects agree and on the *host* they do not; both directions are reported).

## §3 — The two legs that stay out, each with its reason RE-VERIFIED not inherited

* **`a_pQ_u`** — `prices.mod` records it as deliberately undeclared on an arithmetic argument:
  production's `u_gap` is FRACTION class and `piQ_hat` PERCENT class, so on the twin's pp-class
  `AU_U_GAP` in a LOG target the weight is −0.021 × 0.01/100 = **−2.1e-6**, against `a_pQ_w_w`'s
  4.367e-3 — about 1:2000. **That argument is a raw-coefficient comparison and WALL 6 is
  explicitly a CONTRIBUTION test**, so this session re-verifies it in WALL 6's own units
  (|w·h|×std) and reports the number. It is expected to hold by ~3 orders; if it does not, the
  decision is re-opened as a finding, in FINDINGS, not here.
* **`a_pQ_GST`** — no constructible series. Disclosed absence, the `a_ih_ph`/`a_ih_pnew` class.

## §4 — THE CHANGE (one component)

1. **`blocks/prices.mod`**: `AU_PI_GAP` joins `esat_pq` as a member with a **PERCEIVED AR(1)**
   law (`au_pq_pigap_ar_L1`, residual `res_pq_pigap` — a block-local name, consumption's own
   convention, because `res_AU_PI_GAP` belongs to the realized law in `policy.mod`), and is
   declared a **kind ll** component at `a_pQ_pi_w`, `auxname pe_pq_pigap`.
   ⚠ The perceived law is **deliberately NOT cherrypicked** — the realized law is `policy.mod`'s.
   That is the established `AU_I_GAP`/`AU_Y_GAP`/`AU_HD_GAP` convention, not an oversight.
2. **UNITS**: `a_pQ_pi_w` = `a_pQ_pi`/100 = **7.0e-5**. Production's `piQ_hat` is PERCENT class
   and the twin's target is a LOG level, so the bridge is the same `/100` the other three
   weights carry, **visible at its own weight** and in exactly one place.
3. **`blocks/prices.m`**: the weight is **READ from `dynare/aux/model_object.json` and divided
   by 100**, never typed — consumption's convention (`consumption.m:21`). The block report
   prints it beside its production value.
4. `pe_eval_names.m` gains `pe_pq_pigap`; `pilot_gate` WALL 6 gains the prices component-5 row.
   **Extend, never fork** (§1.-91).

**Nothing else moves.** No wall is widened. `dynatol.f` stays typed at 1e-9. The three existing
prices weights are **NOT** re-derived this pass (one change at a time) — see §7.

## §5 — THE K-LADDER (pre-registered; the first failure kills and reverts)

| | test | criterion |
|---|---|---|
| **K0** | the identity this component rests on | `pilot_gate` WALL 11 (`res_AU_PI_GAP`) still machine zero, with its negative control still firing. **No new wall** — §2 |
| **K1** | compile | `prices.mod` compiles; the joint model aggregates |
| **K2** | mint | Design II per-component h finite over every member; the dd GN scalar finite and nonzero; `DESIGN II MINT: ALL PASS`, `STEP 5: ALL PASS` |
| **K3** | host NLS | non-degenerate — `au_ecm_pac_pq` in (0,1), no collapse to a bound |
| **K4** | WALL 6 | the NEW kind-ll component is MATERIALLY loaded (contribution `|w·h|`×std, ratio > 1e-3), and the wall's negative control still fires |
| **K5** | pilot gate | `PILOT GATE: ALL PASS` |
| **K6** | `tot_parking` | `ALL WALLS PASS`, `T_shk` = `T_ec` = 346, **T2/T3 EVALUATED** |
| **K7** | PF battery | `PF PHASE-2: PASS`, LEG C under the unwidened 1e-3, §6.3 `ALL WALLS PASS` |

**Kill clauses** (any one fires ⇒ revert to §1.-96 and write up):
* any `pilot_gate` wall fails, or a negative control stops firing;
* `tot_parking` loses `T_shk` = 346 or T2/T3 become unevaluable;
* **downstream contamination**: any non-price block estimate moves outside 1e-6 relative
  (⚠ the price block is not downstream-isolated the way dwelling was — `AU_PQ` enters the
  policy rule, real income and the trade deflators, so a MOVE in other blocks' *simulated*
  paths is expected and legitimate; the kill clause is on their **estimates**, which are fitted
  on history and must not move at all);
* the **§11.1 ruled property breaks** — the 10y must RISE on a tightening (`cutover_package` C1);
* `fx_ok` or any parity-1 sign leg flips. ⚠ **The PRICE sign leg (WALL P8) is the one at risk
  and it is the §1.-75 load-bearing result**: if the inflation-gap component flips the price
  response positive on a tightening, that is a kill, not a disclosure.

## §6 — PREDICTIONS, stated before the run

* **P-A (direction only, a comparator not a wall)**: parity 1's price leg moves TOWARD
  certified. It reads −0.032709 %/q @Q39 against a certified −0.0748 %/q = **43.73 %**.
  `a_pQ_pi` > 0, so a tightening cuts the inflation gap, cuts the desired price level, and
  should ADD to the disinflation. **Direction only** — a magnitude target would be tuning, and
  §1.-96 is the standing warning that a materially loaded component can move the standard IRF
  by almost nothing for a structural reason.
* **P-B**: the new loop `AU_PQ → AU_PI_GAP → AU_PQ_TARGET(-1) → AU_PQ` is **POSITIVE feedback**
  (higher prices ⇒ higher inflation gap ⇒ higher desired price level), which is the §1.-78
  hazard class. It is predicted STABLE anyway, and the arithmetic is stated so it can be
  checked rather than hoped for: loop gain ≈ `a_pQ_pi_w` × `au_ecm_pac_pq` × 100
  ≈ 7e-5 × 0.10 × 100 = **7e-4 per quarter**, three orders inside unity. `T_valid` must not
  fall. ⚠ If it does, that is a finding, not a tuning target.
* **P-C**: the loop is additionally broken by a lag (the target reads `AU_PI_GAP(-1)` through
  the host's `AU_PQ_TARGET(-1)`), so the backward Newton stays well-posed and K6 is not at risk
  in the way §1.-90's contemporaneous income loop was.
* **P-D**: WALL 6's new row lands between the `AU_I_GAP` row (ratio 1.369e-01) and the
  `AU_PIW_GAP` row (4.311e-03) — `a_pQ_pi_w` is one third of |`a_pQ_i_w`| and the two states are
  the same unit class. **Range, not a point**, and it is allowed to be refuted.

**If P-A fails (the price leg moves AWAY from certified) the port is NOT killed** — unless the
SIGN flips, which is a kill clause. It is production's own live loading at production's own
value, and a wrong-direction magnitude result is a disclosed finding about the twin, not a
licence to retune. Only the K-ladder kills.

## §7 — NAMED, and deliberately NOT taken this pass

`prices.mod` **TYPES** its three existing weights as decimal literals where consumption
**DERIVES** its from `model_object.json`. One of them is already rounded:
`a_pQ_y_w` is typed 0.000738 where `a_pQ_y`/`w_qn_nm`/100 = **0.00073756432…** — a 5.9e-4
relative error, harmless in size and exactly the staleness class this repo treats as its
dominant failure mode. **Not changed here** (it would move a shipped estimate in the same pass
as the port and confound both, §1.-78). The block report gains a REPORT-ONLY line printing each
typed weight beside its `model_object.json`-derived value with the delta, so the next session
sees it. Recorded as a named follow-up.
