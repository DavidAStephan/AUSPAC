# PRE-REGISTRATION — **ITEM A: `check_identity_histories.py` (CHECK H).**
### The guard D3 cost a session for not having.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: endo 304 (aux 64) | orig_endo 240 | exo 108 | param 663 | mod_sha1 23a8a7a13680 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30 -->

Driver: `research/sessions_archive/NEW_SESSION_PROMPT.md` §3A. Prior: `FINDINGS_M6_S8_D3_CONSUMPTION_RENT.md` §1/§4.6.

---

## §1 WHAT IS BEING BUILT, AND WHAT IT IS NOT

**Claim the guard makes:** *every residual-free equation of `dd_twin/model/consumption_joint.mod`
is satisfied by the hand-built history in `dd_twin/data/dbase_updated.mat`.*

Nothing in the battery asserts this. `pilot_gate.m`'s WALL 1 catches a violation only **indirectly**
— at D3 it showed as 46 of 58 walled series degrading from ~1e-10 to ~1e-4 **at once, with no
attribution**, and took three pilot runs (~60 min) plus a hand-written evaluator to name.

⛔ **STATED LIMIT.** It reads the **joint** model. It does **not** re-derive a block's own law, so a
row whose history legitimately encodes the *block* equation (the Zimic split) is adjudicated once in
the pin against a recorded measurement, and thereafter ratcheted on **magnitude**, not re-proved.

⛔ **MATLAB-FREE, and it must stay so** — that is what makes it a two-second acceptance test.

---

## §2 WHAT IS ALREADY MEASURED `[stated]` — exploratory, before any file was written

| | value |
|---|---|
| equations in the joint model | 240, one per line, each tagged `[blockname='',name='X']` |
| residual-free (no `res_` token) | **143** |
| evaluable on the dbase | **129** (14 reference `pe_*` / `pac_expectation_pac_mining`, absent from the dbase) |
| **the six D3 identities** | **ALL at machine zero**: `AU_Q_NM_DEM_L` 4.4e-16, `AU_Q_DIV_L` 2.2e-16, `AU_Q_NMK_DEM_L` 5.6e-17, `AU_YHAT_DOM` 6.9e-18, `AU_XDD` 1.1e-19, `AU_B_H` 0.0 |
| rows above 1e-8 | **7**, listed in §4 |

⭐ **That six-row line is a FOURTH independent confirmation that the D3 revert was clean** — and a
sharper one than `DQB1/2/3`'s token blocks, because it names the six objects D3 actually broke.

⚠ **A defect in my own reading, caught before it produced a result:** the first pass extracted every
equation name as the empty string. `re.search(r"name='...'")` matched inside **`blockname=''`** —
short-inside-long, trap 7's exact class, one day after that trap was written down. Fixed with
`(?<![A-Za-z_])name=`. **Recorded because it would have silently mis-keyed the pin.**

---

## §3 PREDICTIONS — falsifiable, none of them yet measured

* **P1 — THE POSITIVE CONTROL REPRODUCES THREE DOCUMENTED NUMBERS.** Replaying D3 *in memory*
  (`AU_DLN_C += au_chi_csup*au_s_crent*diff(AU_YHAT_DW_GAP)`, no file touched) makes the check fire,
  and the residuals for the three sites D3 never repaired reproduce
  `FINDINGS_M6_S8_D3_CONSUMPTION_RENT.md` §1 **to two significant figures**:
  `AU_XDD` **3.31e-06**, `AU_YHAT_DOM` **2.68e-04**, `AU_B_H` **4.70e-03**.
* **P2 — AND ONE OF THE FOUR MUST *NOT* REPRODUCE.** `AU_Q_DIV_L`'s documented **5.38e-17** was
  measured *after* its own repair; the in-memory replay is the **pre**-repair state, so it must show
  a **non-zero** residual of order `au_w_c × sd(rent leg)` ≈ 1e-4, **not** 5.38e-17.
  ⭑ If `AU_Q_DIV_L` came back at 5.38e-17 the replay would not be doing anything and P1 would be a
  false pass. **P2 is the control on P1.**
* **P3 — the seven split 3 / 3 / 1** by cause: three head-of-sample (one observation each), three
  Zimic-split targets, one deliberate history convention.
* **P4 — the negative control fires.** With the replay applied, **at least 5 of the 6** D3 identities
  breach the wall. (Not 6: `AU_YHAT_DOM`'s and `AU_XDD`'s weights differ by two orders of magnitude
  and a small one could sit under the wall — the claim is deliberately not "all six".)
* **P5 — `param`/`endo`/`mod_sha1` UNCHANGED.** Item A writes no `.mod` and no `.m`. If any count
  moves, something has been edited that should not have been.

## §3.1 ⚠ WHAT I EXPECT TO BE WRONG ABOUT
`dq`-style precision on P1. The documented numbers were printed to three significant figures from a
different dbase vintage — **the same dbase, but reached through the D3 edits**, which also perturbed
`AU_YHAT_DW_GAP`'s own upstream. If P1 lands within a **factor of 2** rather than two significant
figures, the evaluator is still verified and I will say so plainly rather than claim the tighter win.

---

## §4 THE SEVEN, AND THEIR PROPOSED VERDICTS — adjudicated from code, before the pin is written

| row | max resid | rel | proposed | evidence |
|---|---|---|---|---|
| `AU_S_H_GAP` | 4.32e-02 | 2.8e-1 | **HEAD** | **exactly 1** observation over 1e-8, at the first evaluable index |
| `AU_YH_INC_AGG` | 1.19e-03 | 9.3e-3 | **HEAD** | same, 1 observation |
| `AU_YH_DIS_REP` | 8.53e-04 | 6.5e-3 | **HEAD** | same, 1 observation |
| `AU_IH_TARGET` | 3.99e-02 | 1.1e-2 | **ZIMIC** | history satisfies `dwelling.mod:402`'s block law to **2.20e-16** |
| `AU_IB_NM_TARGET` | 6.78e-01 | 1.5e-1 | **ZIMIC** | history satisfies `business_inv.mod:268`'s block law to **4.44e-16** |
| `AU_HH_TARGET` | 1.05e-01 | 1.8e-2 | **ZIMIC** | joint law is the `_live` form; `consumption.mod:547` is the belief form, and `:551` documents why in writing |
| `AU_PCOM_GAP` | 4.83e-01 | 1.00 | **CONVENTION** | `build_dbase.m:868` `AU_PCOM_BAR = AU_PCOM_L; % history convention: bar = level (gap zero)`; `mining.m:300-317` then builds a **varying** `AU_PCOM_GAP` because *"PAC's NLS reads a series for every var_model"* and asserts `std > 0` or it *"would mint a loading of exactly zero"* |

⭐ **`AU_PCOM_GAP` is the one worth reading twice.** The compiled equation says the gap is the
difference of two series the data builder sets **equal**, so the model's own definition forces it to
**zero**, while the history is deliberately given variation so the estimator has a regressor. Both
halves are documented; **nothing had ever put them side by side.** rel = 1.00 says the residual *is*
the whole series.

⚠ **A ZIMIC or CONVENTION verdict is a RECORD, NOT AN ABSOLUTION.** Each pins its measured magnitude
as a **ceiling**; the row fails if the wedge grows. `AU_IB_NM_TARGET`'s **14.9 %** is large enough
that someone should eventually own it — it is written into the pin as such, not filtered away.

---

## §5 KILL CLAUSES
1. ⛔ **P1 fails by more than a factor of 2 ⇒ the evaluator is wrong and IS NOT SHIPPED.** A guard
   that cannot reproduce a known answer is worse than no guard.
2. ⛔ **P2 fails (`AU_Q_DIV_L` returns ~5e-17 under the replay) ⇒ the replay is inert**; P1's pass
   would be an artefact and the whole control is void.
3. ⛔ **P5 fails ⇒ stop and revert.** Item A must not touch the model.
4. ⛔ **Any of the seven cannot be adjudicated from code ⇒ it is pinned `OPEN` with its measurement,
   never given a plausible-sounding verdict.** A row may record an impossibility, never a preference.

## §6 CONTROL SHOWN TO FAIL — run BEFORE being written here (rule 20)
`--negative` applies the D3 replay to an in-memory copy of the dbase and requires the check to FAIL.
⭑ It is a **real historical case, not a synthetic one**. Its count is measured in §7 of the findings,
not asserted here.

⛔ **STOPPING RULE.** If the check cannot be made to reproduce §2's six machine-zeros AND §3's P1/P2
in the same run, item A is reported as failed and item B is **not** started on top of it.
