# DECISION RULE — M4 STEP C: THE FROZEN-STATE AUDIT, AND `AU_S_GAP_LAG`'s LIVE LAW

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 2abd4192e0e6 | repo-head: 7d27187d | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Pre-registered under `WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md` **P3.a**, **before any edit**.
Executes **B4**, named and deferred in `DECISION_RULE_M4B.md` §2 and made the highest-value
remaining M4 item by `FINDINGS_M4_STEP_B.md` §4.1. Production READ-ONLY, never run.

---

## §0 ⭑⭑⭑ THE MEASUREMENT THAT SCOPES THIS STEP — FIVE OF FIFTEEN CORE STATES ARE FROZEN

Swept from the joint model's own `var`/`varexo` declarations and equation list, not from any
document `[stated]`:

| core state | joint model | production | cheaply repairable? |
|---|---|---|---|
| `AU_Y_GAP`, `AU_I_GAP`, `AU_I_GAP_LAG`, `AU_PI_GAP`, `AU_U_GAP`, `AU_QM_GAP`, `AU_S_GAP`, `AU_YHAT_US`, `AU_DPCOM`, `AU_PIBAR` | **ENDO** | endo | — |
| ⛔ **`AU_S_GAP_LAG`** | **`varexo`** | no live variable; the h multiplies **`s_gap(-2)`** | ✅ **an exact identity** |
| ⛔ `AU_G_GAP` | `varexo` | `g_dem_gap` (`:2645`) | ⚠ **units unsettled — §2.2** |
| ⛔ `AU_YHAT_NMK_GAP` | `varexo` | `yhat_nmk_gap` **#71** | ⛔ needs `yhat_nm_dem` — M3 |
| ⛔ `AU_YHAT_DW_GAP` | `varexo` | `yhat_dw_gap` **#72** | ⛔ needs `ph_gap` — M3 |
| ⛔ `AU_PI_M` | `varexo` | `pi_m`, `:3056` | ⛔ needs the import-price block |

⛔⛔ **AND `AU_PI_M` — THE STATE M4 STEP B JUST LANDED — IS ONE OF THEM.** Its |h| is tiny
(0.11 % of `pQ_nm`), so the number barely moves, but structurally the milestone shipped a state
the live model cannot move. **Recorded against my own step, not buried.**

### 0.1 ⭑⭑⭑ THE COST, PER BLOCK — AND IT IS THE NUMBER CHECK B CANNOT SEE
Production's |h| share carried by states that are `varexo` in the twin `[stated]`:

| block | Check B REPRODUCED | ⛔ **IRF-INERT share of |h|** |
|---|---:|---:|
| `pQ_nm` | **95.13 %** | ⛔ **14.04 %** |
| `ih` | 99.98 % | ⛔ **11.71 %** |
| `c` | 99.63 % | 4.87 % |
| `ib_nm` | 98.95 % | 1.14 % |
| `n_nm` | 99.99 % | 0.21 % |
| `ib_m` | 100.00 % | **0.00 %** |

⭑⭑⭑ **`pQ_nm` REPRODUCES 95 % OF PRODUCTION'S BELIEF VECTOR AND CANNOT MOVE 14 % OF IT.**
**Check B measures whether the twin's h EQUALS production's h. It does not measure whether the
twin can MOVE the states that h multiplies.** Those are different claims — the same distinction
as `PRESENT` vs `REPRODUCED` (§1.-173), one level up — and **no guard reads it**. §2.3 builds one.

---

## §1 WHY `AU_S_GAP_LAG` IS THE ONE TO DO, AND WHY IT IS NOT A JUDGEMENT CALL

1. ⭑ **Production has no live `s_gap_lag` variable at all.** `au_pac.mod:2127` multiplies
   **`s_gap(-2)`** through `h_pac_c_var_s_gap_lag_lag_1` `[stated]`. So the faithful twin object
   is the **exact identity** `AU_S_GAP_LAG = AU_S_GAP(-1)`, which makes `AU_S_GAP_LAG(-1)`
   **exactly** `AU_S_GAP(-2)`. **No new data, no new parameter, no estimate, no unit question.**
2. ⭑⭑ **The pattern already exists, working, one file over.** `policy.mod:167-168` does precisely
   this for the other core lag-state — `AU_I_GAP_LAG = AU_I_GAP(-1);`, **no residual**, declared
   in the owning block's `var`, cherrypicked in `policy.m`, with `dbase.AU_I_GAP_LAG =
   dbase.AU_I_GAP.lag(1)` (`policy.m:45`). **This step copies it into `financial`, which owns
   `AU_S_GAP`.** ⛔ It is not a new idiom and must not become one.
3. ⭑ **It is the largest cheaply-repairable share**: 3.46 % of `pQ_nm` — **more than half** of
   what M4 STEP B's whole milestone bought that block (6.60 pp).

---

## §2 THE CHANGE, IN FULL

**C1 — `dd_twin/blocks/financial.mod`:** declare `AU_S_GAP_LAG` in the block's `var`, and add
```
  [name='AU_S_GAP_LAG']
  AU_S_GAP_LAG = AU_S_GAP(-1);
```
⛔ **NO RESIDUAL.** It is an identity, not a behavioural equation; a residual would let the "lag"
drift from the actual lag. That is `policy.mod:168`'s own choice for the same object class.

**C2 — `dd_twin/blocks/financial.m`:** `dbase.AU_S_GAP_LAG = dbase.AU_S_GAP.lag(1);` and
`'AU_S_GAP_LAG'` into the `cherrypick` list — the `policy.m:45,251` pattern exactly.
⚠ `financial` runs **before** the core blocks in `run_pilot`, so `belief_core_dbase`'s
`need('AU_S_GAP_LAG')` will correctly skip its own construction. **Verified, not assumed.**

### 2.1 ⛔ WHAT THIS STEP DOES **NOT** TOUCH
`AU_YHAT_NMK_GAP` / `AU_YHAT_DW_GAP` (M3's quasi-industries; they need `yhat_nm_dem` and
`ph_gap`) and `AU_PI_M` (production's live import-price composite, `au_pac.mod:3056`). **They are
the BIG ones** — together 9.83 % of `pQ_nm` and 10.61 % of `ih` — and they are **real work, not
this step**.

### 2.2 ⛔⛔ `AU_G_GAP` IS SCOPED AND **REFUSED FOR NOW**, ON A UNIT QUESTION I CANNOT SETTLE
Production's live `g_dem_gap = g_dem_gap(-1) + (dln_g - g_g)` (`:2645`), and the twin has both
ingredients (`AU_G` endo, `au_g_g = 0.75` = production's `g_g` exactly). **But its unit class is
ambiguous and the ambiguity is real, not fussiness:** `dln_g` (`:3098`) has steady state `g_g` =
**0.75**, which reads as PERCENT, while the same equation adds `b0_g*(ln_QN_gc_target(-1) -
ln_G(-1))`, a **log-level** difference. Meanwhile `phi_g_belief*b_g_gap(-1)` enters `b_yhat_nm`
(`:2075`) **with no bridge**, and `b_yhat_nm` is FRACTION — so `b_g_gap` is FRACTION, and
production mints h off `b_g_gap` but applies it to `g_dem_gap`.
⇒ **Writing the law would require choosing a bridge, and CLAUDE.md is explicit that an implicit
rescale is "the seam that has caused repeated 100× errors."** It is worth **0.44–0.91 %**.
⭑ **A refusal on a named, checkable question is a finding, not a licence** — the driver's own
rule. Settling it is a scoping task with a written answer, not a guess made mid-step.

### 2.3 ⭑⭑⭑ C3 — **CHECK F**, THE GUARD §0.1 SHOWS IS MISSING
`dd_twin/aux/check_frozen_states.py`. For every state the shared belief core declares: is it
**endogenous in the compiled joint model**? Report production's |h| share carried by the frozen
ones, **per block**, and **ratchet that share downward** in `frozen_states_pin.txt`.
* ⭑ **It is the exact analogue of production's Check J one level up.** Check J catches "a channel
  is wired but its coefficient is zero"; Check F catches **"the coefficient is right and the
  state cannot move."** `FINDINGS_M4_STEP_A.md` proved that case contributes **exactly
  0.000e+00** to any IRF.
* ⛔ **It is a RATCHET with an adjudication file, not a threshold** — the four states it will
  report as frozen after this step are `EXPECTED`, each naming the milestone that owns it, on the
  `zero_loaded_verdicts.txt` pattern. **It fails on the NEXT one, not on the known ones.**
* ⚠ **STATED LIMIT, written into the guard**: an |h| share is **not** a variance contribution. It
  says "this weight cannot move", not "this much of the IRF is wrong" — Check J's own stated
  limit, inherited.
* It must be shown to **FAIL on a negative control** (a live state declared frozen).

---

## §3 NUMBERED PREDICTIONS

| # | prediction | instrument |
|---|---|---|
| **P1** ⭑ | `AU_S_GAP_LAG` becomes **ENDO** in the joint model; the frozen set falls **5 → 4** | Check F |
| **P2** ⭑ | the IRF-inert share falls: `pQ_nm` **14.04 → 10.58 %**, `c` 4.87 → 4.60, `ih` 11.71 → 11.52, `ib_nm` 1.14 → 1.03 | Check F |
| **P3** | **Check B is essentially UNCHANGED.** The mint sees the CORE's belief law, which this step does not touch; only the JOINT model gains an equation. ⚠ Not predicted bit-identical — `financial` re-runs and `AU_S_GAP_LAG`'s dbase history changes owner | Check B |
| **P4** | **`MEAN(LIVE)` does not fall** below 98.3 % | Check B |
| **P5** ⭑ | **the `eps_s` family moves, and by MORE than M4 STEP B's ≤8.4e−03** — this is the first step that lets an FX belief state transmit. ⚠ **NOT predicted to change any verdict**: `FINDINGS_M4_STEP_A.md` attributes the `eps_s/consumption_pct` inversion to `AU_Y_GAP`'s loading, **not** to the FX pair | `diff_legs.py` |
| **P6** | `TOTALGAP` / `INSIDE` **non-gating** either way; ⛔ **neither re-pinned** | Check Z |
| **P7** | the twelve guards end where `FINDINGS_M4_STEP_B.md` §8 left them, **plus Check F** | the sweep |

### ⛔ KILL CLAUSES — pre-registered, not editable after the result
1. **KILL-1 — Check F's negative control does not visibly fail** ⇒ the new guard proves nothing;
   fix it before its output is quoted anywhere.
2. **KILL-2 — the ratchet.** Any block's REPRODUCED **falls**, or wrong-signed states **rise**,
   unadjudicated ⇒ revert.
3. **KILL-3 — `MEAN(LIVE)` falls below 98.3 %** ⇒ revert.
4. **KILL-4 — a leg SIGN FLIPS.** ⛔ A wrong sign passes every magnitude gate (CLAUDE.md). If one
   flips, it is **disclosed at the top of the record** and adjudicated explicitly — never left to
   a tier count, and never traded against the fidelity number.
5. **KILL-5 — the identity is not an identity.** If `AU_S_GAP_LAG` in the solved joint model does
   not equal `AU_S_GAP(-1)` to solver tolerance, the wiring is wrong ⇒ revert.

### ⚠ WHAT WOULD **NOT** BE A KILL
`TOTALGAP`/`INSIDE` moving (P6). The `eps_s/consumption_pct` inversion **not** being repaired —
it is attributed elsewhere and no prediction here says it moves. The other four frozen states
staying frozen — §2.1/§2.2 name each and its owner.

## §4 NON-NEGOTIABLES
Production (`dynare/`) READ-ONLY, never run, never written. **No re-estimation** (§1.-136; that is
M8). **No object substituted for a missing one** — §2.2 is that rule applied to `AU_G_GAP`.
Neither ratchet re-pinned. Comparator bands are WARNINGS; gate walls BLOCK. Claims marked
`[stated]` / `[inferred]` / `[assumed-absent]`. **Record a kill as fully as a landing, and report
what got WORSE as prominently as what improved.** Never commit, push, branch or stash unless the
principal asks.
