# DECISION RULE — M4 STEP B: `pi_m` INTO THE SHARED CORE, AND THE INSTRUMENT THAT PAYS FOR IT

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-joint-sha1: c590c18f26ec | repo-head: 5b3065d7 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Pre-registered under `WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md` **P3.a**, **before any edit**.
Executes `research/model_build/dd_twin_port/WORKFLOW_dd_twin_M4_LABOUR_NOMINAL_FX.md` **§2.3 with §2.2**, which the driver
requires to land together (*"it should land WITH §2.3, which is what pays it"*). Follows
`FINDINGS_M4_STEP_A.md`. Production READ-ONLY, never run.

---

## §0 THE RULING THIS STEP RESTS ON, MADE EXPLICIT

`FINDINGS_M4_STEP_A.md` §6.2 surfaced a decision and recommended it. **The principal's
instruction of 2026-08-27 — *"implement what you recommend"* — is taken as that ruling:**

> ⚖ **`dynare/aux/aux_consumption.mod` MAY BE A SECOND READ-ONLY AUTHORITY FOR COMPANION
> COEFFICIENTS, under three conditions**, all of which this step implements:
> 1. **the value is PARSED from the satellite, never typed** — the generator's existing
>    never-hand-copy rule, extended rather than relaxed;
> 2. **every satellite-read value carries a stated relation to the compiled model**, printed on
>    every run, so a divergence is *visible* rather than discovered later;
> 3. **the port is accepted only against production's own frozen literals** — Check B's `pi_m`
>    ratio. A value that cannot be validated that way is not landed.

⭑ **Why this is a narrowing, not a licence.** `make_belief_core.py` **already** reads
`aux_consumption.mod` for every equation it emits, cited line by line; only its *values* came
from elsewhere. The satellite is production, is read-only, and is not re-run. ⛔ **It does NOT
license reading the satellite for anything a compiled value exists for** — where both exist the
compiled model wins, which is Check N's doctrine unchanged.

---

## §1 ⭑⭑⭑ THE FINDING THAT MUST LAND WITH THIS CHANGE OR IT IS A 100× ERROR

⛔⛔ **`belief_core_decl.inc` LABELS `AU_S_GAP` AND `AU_S_GAP_LAG` `fraction`. THEY ARE
`percent`.** Two independent determinations, neither a comment `[stated]`:

1. **Construction.** `build_dbase.m:603-604`: `ln_twi = 100*log(twi)`;
   `AU_S_GAP = -(ln_twi - mean(ln_twi))`. A **100×** log deviation is PERCENT.
2. **The certified normalisation.** `shock_index.csv`, `eps_s`: a *10 % appreciation* has
   `target_size` **−10.0000** on `q1_AU_S_GAP`, against production's `impulse_R0`
   **−0.094183952** on the same object. **−10 vs −0.094** is the two unit classes side by side.

⭑ **It has been harmless ONLY because no core equation reads `AU_S_GAP`** — which is exactly the
inertness this step removes. **The mislabel becomes live the moment `var_pi_m` lands**, because
`b_pm_s_belief = 54.9` is calibrated against production's **fraction** `s_gap`. Without a bridge
the twin's FX→import-price belief channel would be **100× too strong**.

⛔⛔⛔ **AND IT IS A COMPENSATING PAIR — the class Check B's own `yhat_us` comment documents in
capitals.** The `/100` in the equation and the `x100` in Check B's `BRIDGE_CONST` must land
**together**. Fixing either alone is *worse than fixing neither*: the equation alone makes a
correct comparison read as broken; the bridge alone makes a 100×-wrong model read as correct.

---

## §2 THE CHANGE, IN FULL

**B1 — `dd_twin/aux/make_belief_core.py`.**
* `pi_m` moves from `BLOCKED` into `CORE` as `('pi_m', 'AU_PI_M', 'percent')`.
  ⛔ **Its BLOCKED reason was misclassified and that is recorded, not quietly dropped**: it cited
  `au_pac.mod:3056`, the **LIVE** import-price law, for a row the generator builds from the
  **BELIEF** block. `aux_consumption.mod:216`'s `var_pi_m` reads only `s_gap` and `s_gap_lag`,
  **both already in the core**. ⭑ Identical to the `b_yhat_nmk_gap`/`b_yhat_dw_gap` rows M3
  STAGE B withdrew, and it is the driver's own trap **§6.8**.
* **`AU_S_GAP` / `AU_S_GAP_LAG` relabelled `percent`** (§1).
* A new **`SAT_PARAMS`** mechanism: parse `rho_pm` and `b_pm_s_belief` from
  `dynare/aux/aux_consumption.mod`, **error** if absent, and **print a compiled cross-check per
  value on every run** (`rho_pm` vs `rho_pm_ne`; `b_pm_s_belief` vs `100*b_sr_pm`).
* the emitted equation, with the **visible** bridge §1 requires:
```
  [name='AU_PI_M']
  AU_PI_M = bc_rho_pm*AU_PI_M(-1) + (1-bc_rho_pm)*bc_pi_ss_au
          + bc_b_pm_s_belief*((AU_S_GAP(-1) - AU_S_GAP_LAG(-1))/100) + res_bc_pi_m;
```
* the `AU_PI_GAP` leg production writes at `aux_consumption.mod:192`, **no bridge** (both
  PERCENT): `+ bc_beta_pc_m_belief*(AU_PI_M(-1) - AU_PIBAR(-1))`.
  ⚠ **The `alpha_pc_belief*(piQ - pibar_au)` leg stays UNPORTED** — `piQ` is `DATA`-blocked. So
  the twin loads `AU_PIBAR` at `−beta_pc_m_belief = −0.0193` where production loads
  `−(alpha_pc_belief + beta_pc_m_belief) = −0.0191`. **A 1.0105× under-port, disclosed here and
  expected in Check B as a `pibar_au` ratio near 1.01.**

**B2 — `dd_twin/aux/check_belief_fidelity.py` (this is §2.2).**
* `STATE` gains `AU_S_GAP→s_gap`, `AU_S_GAP_LAG→s_gap_lag`, `AU_PIBAR→pibar_au`,
  `AU_PI_M→pi_m`. Each is today counted **twice in opposite directions** — `EXTRA` on the twin
  side and `MISSING` on production's (`FINDINGS_M3_STAGE_C.md` §3).
* `BRIDGE_CONST` gains `s_gap: x100` and `s_gap_lag: x100` (§1). ⛔ **No bridge for `pibar_au` or
  `pi_m`** — both PERCENT on both sides.
* ⭑ **This is an INSTRUMENT CORRECTION and is recorded as one, never as a gain** — the same
  wording M3 STAGE B used for `AU_QM_GAP`.

**B3 — `eqtags`.** `AU_PI_M` is added to `consumption`, `prices`, `dwelling`, `business_inv`
(nm) and `employment`; `consumption` and `prices` additionally gain `AU_S_GAP`, `AU_S_GAP_LAG`,
`AU_PIBAR`, which `DECISION_RULE_M3C.md` §2 and `prices.mod:341-345` excluded **because they
minted exactly zero without `pi_m`** — the condition this step removes.
⛔ **`mining` (`ib_m`) GETS NOTHING.** Production's `h_pac_ib_m_var_*` is **EXACTLY 0.000000** for
all four states `[stated]`. Adding them would ship four wired-and-weightless channels — **KILL-4,
and Check J's whole subject.**

**B4 — NOT IN THIS STEP, AND NAMED.** `AU_S_GAP_LAG` is **`varexo` in the joint model**
`[stated]`, so the ported ERPT channel will respond to the FX *level* rather than to the
*change* production writes. Giving it a live law (`AU_S_GAP_LAG = AU_S_GAP(-1)`, production's own
object, no new data) is a **`financial` change with its own measurement** and is deliberately
separated so this step's number stays attributable.

---

## §3 ⭑⭑⭑ THE CONTROLS — RUN BEFORE ANYTHING IS SCORED

1. **NC-M4B-A — the satellite values are what production compiled its companion with, and the
   test is production's OWN frozen literals.** After the mint, Check B's `pi_m` row for `pQ_nm`
   (production h **+3.194e-04**, above `H_FLOOR`) must read a ratio in `RATIO_OK`. **That single
   number validates `rho_pm` AND `b_pm_s_belief` AND the `/100` bridge at once**, against the
   compiled model, with no new authority trusted. **This is condition 3 of §0.**
2. ⭑⭑⭑ **NC-M4B-B — THE BRIDGE CONTROL, AND IT IS THE ONE THAT CAN VISIBLY FAIL.** A
   MATLAB-free script re-derives `AU_S_GAP`'s unit class from `build_dbase.m`'s own construction
   and from `shock_index.csv`'s certified normalisation, and asserts they **agree** and that the
   emitted core declares `percent`. **It must be shown to FAIL when the `/100` is removed from
   the emitted equation** (§1.-56: a control that cannot visibly fail proves nothing).
3. **NC-M4B-C — the generator refuses a default.** Deleting `rho_pm` from a copy of the
   satellite must make `make_belief_core.py` **error**, not emit a default.
4. **CONTROL — no block is given a state production loads at exactly zero.** Asserted for
   `ib_m` against `model_object.json`.

---

## §4 NUMBERED PREDICTIONS

| # | prediction | instrument |
|---|---|---|
| **P1** ⭑⭑⭑ | `pQ_nm` **88.55 → ≥ 94 %**. Its four missing states are worth **6.60 pp** `[stated: arithmetic on the compiled literals]`, so the ceiling is **95.15 %**, and `tau_GST_gap` (4.84 %) is what remains — **NOT M4 work** | Check B |
| **P2** | `c` **99.20 → ≥ 99.5 %** (its four are worth 0.45 pp) | Check B |
| **P3** | **MEAN(LIVE) 95.9 → ≥ 97.5 %** | Check B |
| **P4** | `pibar_au` scores `ok` at a ratio **near 1.01**, the disclosed `alpha_pc_belief` under-port (B1), **not** near 1.00 | Check B |
| **P5** | `ib_nm` / `ih` / `n_nm` (DORMANT-RESYNC) **do not fall**; their `s_gap`/`s_gap_lag` rows go `MISSING`/`EXTRA` → **scored and `ok`** | Check B ratchet |
| **P6** | **`AU_PI_M` mints NON-ZERO in every block that carries it** — it is read by `AU_PI_GAP`, which every target reads | Check B / KILL-4 |
| **P7** | **TOTALGAP / INSIDE move**, and `eps_s`-family legs are the likeliest to. **Non-gating** (workflow R2), and ⛔ **neither ratchet is re-pinned** (driver §1) | Check Z |
| **P8** | the twelve guards `B/S/V/C/L/R/T/U/W/X/Y/Z` end where `FINDINGS_M4_STEP_A.md` §0 recorded them, **bar** the changes this rule names | the sweep |

### ⛔ KILL CLAUSES — pre-registered, not editable after the result
1. **KILL-1 — NC-M4B-B fails, or does not visibly fail on the removed `/100`** ⇒ the unit class is
   not established. **Stop before scoring anything.**
2. **KILL-2 — NC-M4B-A fails**: `pQ_nm`'s `pi_m` ratio outside `RATIO_OK` ⇒ the satellite values
   are **not** what production compiled with, §0's condition 3 is unmet, and the port is
   **REVERTED**. ⭑ This is the clause that makes the §0 ruling falsifiable rather than assumed.
3. **KILL-3 — the ratchet.** Any block's REPRODUCED **falls**, or wrong-signed states **rise**,
   unadjudicated ⇒ revert.
4. **KILL-4 — a state added to any companion mints EXACTLY zero** ⇒ wired-but-weightless; not
   shipped inert.
5. **KILL-5 — `MEAN(LIVE)` falls below 95.9 %** ⇒ revert.

### ⚠ WHAT WOULD **NOT** BE A KILL
`TOTALGAP`/`INSIDE` moving (P7). `eps_s/consumption_pct` **not** being repaired — `FINDINGS_M4_STEP_A.md`
attributes it to `AU_Y_GAP`'s loading and the frozen live sector gaps, **not** to `pi_m`; this
step is not aimed at it and **no prediction here says it moves**. `tau_GST_gap` staying MISSING in
`pQ_nm` — it is not M4 work. `piQ` staying blocked — `DATA`.

## §5 NON-NEGOTIABLES
Production (`dynare/`) READ-ONLY, never run. **No re-estimation** (§1.-136; that is M8). **No
object substituted for a missing one.** Neither `TOTALGAP` nor `INSIDE` re-pinned as a side
effect. Comparator bands are WARNINGS; gate walls BLOCK. Claims marked `[stated]` / `[inferred]`
/ `[assumed-absent]`. **Record a kill as fully as a landing, and report what got WORSE as
prominently as what improved. When a measurement refutes something published here, WITHDRAW IT IN
THE RECORD.** Never commit, push, branch or stash unless the principal asks.
