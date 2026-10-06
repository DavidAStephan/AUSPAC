# FINDINGS — M4 STEP C: THE FROZEN-STATE AUDIT, `AU_S_GAP_LAG` LIVE, AND A GUARD FOR THE THING CHECK B CANNOT SEE

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 7b42b4589b87 | repo-head: 7d27187d | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Executes **B4**, named and deferred at `DECISION_RULE_M4B.md` §2 and made the highest-value
remaining M4 item by `FINDINGS_M4_STEP_B.md` §4.1. Pre-registered in `DECISION_RULE_M4C.md`
**before any edit**. Production READ-ONLY, never run, never written. **Tree dirty.**

---

## §0 THE HEADLINE

⭑⭑⭑ **THE REAL RESULT IS THE AUDIT, NOT THE ONE-LINE FIX.** Sweeping the joint model's own
declarations: **five of the shared core's fifteen states are `varexo` — the live model cannot move
them** — and a frozen state's h contributes **exactly 0.000e+00** to any IRF (measured,
`m4a_hprobe.m`, eleven variants). The cost, which **no instrument was reading**:

| block | Check B REPRODUCED | ⛔ IRF-INERT |h| — **before** | **after** |
|---|---:|---:|---:|
| `pQ_nm` | **95.13 %** | ⛔ **14.04 %** | **10.58 %** |
| `ih` | 99.98 % | 11.71 % | 11.52 % |
| `c` | 99.63 % | 4.87 % | 4.59 % |
| `ib_nm` | 98.95 % | 1.14 % | 1.03 % |
| `n_nm` | 99.99 % | 0.21 % | 0.20 % |
| `ib_m` | 100.00 % | 0.00 % | 0.00 % |

⭑⭑⭑ **`pQ_nm` REPRODUCES 95 % OF PRODUCTION'S BELIEF VECTOR AND COULD NOT MOVE 14 % OF IT.**
**Check B compares COEFFICIENTS; it does not ask whether the model can move the states they
multiply.** Those are different claims — `PRESENT` vs `REPRODUCED` (§1.-173) one level up.
**`dd_twin/aux/check_frozen_states.py` (CHECK F) now reads it, and ratchets it.**

⛔⛔ **AND `AU_PI_M` — THE STATE M4 STEP B LANDED HOURS EARLIER — IS ONE OF THE FIVE.** Its |h| is
0.11 % of `pQ_nm` so the number barely moves, but structurally that milestone shipped a state the
live model cannot move. **Recorded against my own step.**

---

## §1 WHAT LANDED, AND WHY IT WAS NOT A JUDGEMENT CALL

`AU_S_GAP_LAG` is now **endogenous**, by an **identity**:

```
  [name='AU_S_GAP_LAG']
  AU_S_GAP_LAG = AU_S_GAP(-1);        // financial.mod; joint model line 1218, verbatim
```

1. ⭑ **Production has no live `s_gap_lag` variable at all** — `au_pac.mod:2127` multiplies
   **`s_gap(-2)`** through `h_pac_*_var_s_gap_lag_lag_1` `[stated]`. So the faithful twin object
   is exactly this identity, making `AU_S_GAP_LAG(-1)` **exactly** `AU_S_GAP(-2)`. **No new data,
   no new parameter, no estimate, no unit question.**
2. ⭑⭑ **The pattern already existed, working, one file over**: `policy.mod:167` does precisely
   this for the other core lag-state (`AU_I_GAP_LAG = AU_I_GAP(-1);`), **no residual**,
   cherrypicked, with `dbase.AU_I_GAP_LAG = dbase.AU_I_GAP.lag(1)` at `policy.m:45`. **Copied,
   not reinvented.** ⛔ No residual here either: an identity with a residual lets the "lag" drift
   from the actual lag.
3. ⭑ **It was the largest cheaply-repairable share** — 3.46 % of `pQ_nm`, **more than half** of
   everything M4 STEP B's whole milestone bought that block.

⭑ **`financial` owns `AU_S_GAP` and runs at `run_pilot.m:131`, before every core block (140+)**,
so `belief_core_dbase.m`'s `need('AU_S_GAP_LAG')` correctly skips its own construction and the
series has **exactly one definition**. Verified, not assumed.

---

## §2 RESULT AGAINST THE PRE-REGISTRATION

| # | prediction | outcome |
|---|---|---|
| **P1** | frozen set **5 → 4** | ✅ |
| **P2** ⭑ | `pQ_nm` **14.04 → 10.58 %**, `c` → 4.60, `ih` → 11.52, `ib_nm` → 1.03 | ✅ **10.58 / 4.59 / 11.52 / 1.03** — to the last printed digit |
| **P3** | Check B essentially unchanged (the mint sees the CORE, which this step does not touch) | ✅ every block identical to M4 STEP B |
| **P4** | `MEAN(LIVE)` does not fall below 98.3 % | ✅ **98.3 %** |
| **P5** ⭑ | the `eps_s` family moves, and by **MORE** than STEP B's ≤8.4e−03 | ✅ **1.55e−02**, ~1.8× — **the first step that lets an FX belief state transmit** |
| **P6** | `TOTALGAP`/`INSIDE` non-gating, neither re-pinned | ✅ **103 / 8**, unchanged, not re-pinned |
| **P7** | the guards end where §8 of STEP B left them, plus Check F | ✅ |

**KILL CLAUSES: none fired.** KILL-1 — Check F's negative control (forcing the busiest LIVE state,
`AU_Y_GAP`, frozen) **visibly FAILS**. KILL-2/3 — no REPRODUCED fell, no wrong-signed state rose.
KILL-4 — **zero sign flips, zero verdict changes, zero peak-quarter changes across 136 legs**.
KILL-5 — the identity is in the compiled joint model verbatim (line 1218).

---

## §3 ⭑⭑⭑ CHECK F — WHAT IT IS, AND WHAT IT DELIBERATELY IS NOT

`dd_twin/aux/check_frozen_states.py`, ratcheted by `frozen_states_pin.txt`.

* ⭑ **It is production's Check J one level up.** Check J catches *"the channel is wired and its
  coefficient is zero"*; Check F catches *"the coefficient is RIGHT and the state cannot move."*
  Both ship a channel that transmits nothing while every stability gate stays green.
* ⭑ **It reuses Check B's own `STATE` map** by import, so the two instruments cannot disagree
  about what a state is.
* ⛔ **A RATCHET, NOT A THRESHOLD.** Every frozen state carries an `EXPECTED`/`OPEN` verdict and
  **`EXPECTED` must NAME THE MILESTONE THAT OWNS IT** — the `zero_loaded_verdicts.txt` pattern,
  and §0's doctrine (*a row that cannot name an impossibility is a to-do, not a licence*) applied
  to a second ledger. It fails on the **next** frozen state, not on the known four.
* ⚠⚠ **STATED LIMIT, written into the guard: an |h| SHARE IS NOT A VARIANCE CONTRIBUTION.** It
  says *"this weight cannot move"*, **not** *"this much of the IRF is wrong"*. Check J's own
  stated limit, inherited rather than quietly dropped.

### 3.1 ⚠ A DEFECT IN MY OWN GUARD, CAUGHT BY RUNNING IT
Its first version pinned shares to **2 dp** and compared at **full precision**, so `ih` and
`pQ_nm` failed at `11.52 % > 11.52 %` on the third decimal — **a share that had not risen.** ⭑ *A
guard that fails on its own rounding trains you to ignore it.* The ratchet is now enforced at the
pin's stated precision, with the reason written in.

---

## §4 ⛔ WHAT IS **NOT** DONE, AND WHY — EACH WITH A NAMED OWNER

The four states still frozen, and they are **the big ones**: together **9.83 %** of `pQ_nm` and
**10.61 %** of `ih`.

1. ⛔ **`AU_YHAT_NMK_GAP` (5.16 % of `pQ_nm`) and `AU_YHAT_DW_GAP` (4.67 %) — M3.** Production's
   LIVE laws (`:2285` / `:2288`, endo **#71 / #72**) read `yhat_nm_dem` and `ph_gap`, which the
   twin does not construct. **These are the quasi-industries — the content of the WITHDRAWN
   `PD-1` row — and they are M3's own §6 item 2.** Their BELIEF laws are ported; it is the LIVE
   side that is missing. ⭑ **This is also `FINDINGS_M4_STEP_A.md`'s repair for the
   `eps_s/consumption_pct` inversion**, so the two now point at the same work.
2. ⛔⛔ **`AU_G_GAP` (0.20–0.91 %) — REFUSED ON A UNIT QUESTION, NOT ON COST.** Production's live
   `g_dem_gap = g_dem_gap(-1) + (dln_g − g_g)` (`:2645`), and the twin **has both ingredients**
   (`AU_G` endogenous, `au_g_g = 0.75` = production's `g_g` exactly). **But its unit class is
   genuinely ambiguous:** `dln_g` (`:3098`) has steady state `g_g = 0.75`, which reads PERCENT,
   while the same equation adds `b0_g*(ln_QN_gc_target(-1) − ln_G(-1))`, a **log-level**
   difference; meanwhile `phi_g_belief*b_g_gap(-1)` enters the **FRACTION** `b_yhat_nm` (`:2075`)
   **with no bridge**. ⇒ **writing the law means CHOOSING a bridge**, and CLAUDE.md names the
   implicit rescale as *"the seam that has caused repeated 100× errors"*. ⭑ **A refusal on a
   named, checkable question is a finding, not a licence** — and it is worth under 1 %.
3. ⛔ **`AU_PI_M` (0.11 %) — M4.** Production's live `pi_m` is `au_pac.mod:3056`, a two-way
   weighted composite of energy and non-energy import prices; the twin has no import-price block.

**Also not done:** §2.1 (`dwelling`) still scoped not written; `piQ` still `DATA`-blocked (and it
will hit M4 STEP B's provenance wall too — `rho_piQ` is satellite-only); `tau_GST_gap` (4.84 % of
`pQ_nm`) untouched and not M4 work; **neither `TOTALGAP` nor `INSIDE` re-pinned**; Check X's S4
pin not raised; Checks U and W still failing, both pre-existing.

---

## §5 GUARDS ON ONE TREE — NOW THIRTEEN
`B` PASS · `S` PASS · `V` PASS · `C` PASS · `L` PASS · `R` PASS · `T` PASS · ⭑ **`F` PASS (new)** ·
⛔ `U` FAIL · ⛔ `W` FAIL · ⛔ `X` FAIL(2) · `Y` 1 hit · ⛔ `Z` FAIL(32).
**Every failure PRE-EXISTING; none worsened.** Battery: `PILOT GATE: ALL PASS`, 12 × `PORTED`,
tier-1 **14**, tier-2 **65**, tier-3 **81 of 83**, UNATTRIBUTED **26**, phase attribution **25/25
LOCALISED, 0 OPEN** — every one unchanged. Zero aborts on all seven battery logs. Twin object:
`endo 156 (aux 53) | exo 59 | param 440 | mod_sha1 7b42b4589b87`.

## §6 NON-NEGOTIABLES OBSERVED
Production READ-ONLY, never run, never written. No re-estimation. **No object substituted for a
missing one — §4.2 is that rule applied to `AU_G_GAP`, and refusing it is the point.** Neither
ratchet re-pinned. Claims marked `[stated]` / `[inferred]`. A defect in my own new guard reported
as prominently as the result.
