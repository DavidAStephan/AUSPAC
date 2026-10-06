# PRE-REGISTRATION — M6 STAGE 7 STEP I: THE FIRST ONE-HOP BATCH (five INERT rows, three blocks)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: e5a18608 (committed) | flags: REGIME=0 COMFX=0 OPS=0 | stamped retroactively 2026-08-29: this document was written in the same session as its step but predates the stamp discipline being applied to it; the model-sha1 is the one that was live throughout that session -->

<!-- twin: endo 276 (aux 64) / orig_endo 212 / exo 100 / param 639 | mod_sha1 9447e9f91115 | repo-head: e4cc5365 + dirty | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

**Written BEFORE any edit.** Successor to STEP G2 + STAGE 8a. Driver: `research/sessions_archive/NEXT_SESSION_PROMPT.md`
step 1 (the one-hop tranche). Production `dynare/` READ-ONLY.

---

## §1 ⛔⛔⛔ A MEASURED CORRECTION TO THE DRIVER I WROTE THREE HOURS AGO

The driver's §3.1 orders the tranche by block and calls the supply/potential batch *"cheap AR(1)s and
identities — **start here**"*. **Measured, that ordering is wrong on value.** Applying trap 25's
reader test — *does any equation that exists in the twin today read this row?* — to all 36 available
rows:

| | rows | meaning |
|---|---|---|
| ⭐ **USEFUL NOW** | **10** | a live twin equation could be wired to read it the day it lands |
| ⛔ **INERT ON ARRIVAL** | **26** | faithful, but **nothing in the twin can read it** until a later stage |

The driver's recommended first batch is **almost entirely in the second column**, and three of its six
rows (`ln_pot_trend`, `ln_nmk_resid`, `lfp_star_gap`) have readers that are **exactly STAGE 8b's
quasi-industries**. ⭐ **The one-hop closure answers "is it portable", never "is it useful", and those
are different questions** — the same distinction Check C draws between *a counterpart exists* and
*fidelity is achieved*, one level up.

⛔ **INERT IS NOT A REASON TO REFUSE.** The charter is *port production in full*, and
`coverage_map_pin.txt` already carries **14** rows disclosed `INERT` and ported anyway
(`pi_Q_dw`: *"carried because the object is real and cheap and its absence would be the silent
kind"*). It is a reason to **order** and to **disclose**, not to skip.

⇒ **THIS STEP TAKES INERT ROWS DELIBERATELY**, because they are pure COVERAGE at **zero IRF risk**,
and it defers every USEFUL row to its own pre-registered step — each of those is a live wiring change
with IRF consequences, which is the class STEP G proved can be explosive.

⛔ **TWO ROWS FROM THE DRIVER'S OWN FIRST BATCH ARE DEFERRED, WITH REASONS:**
- **`ln_pot_trend` / `ln_nmk_resid` → STAGE 8b.** Their unit class is **undetermined until their
  readers exist**. Production's `ln_pot_trend = ln_pot_trend(-1) + g_y` with `g_y = 0.75` **%/q**
  (`supply.mod:342`: *"g_world = g_y = 0.75 is %/q"*), while the twin's log-levels are **plain logs**
  (`supply.mod:503` writes `au_g_y/100` against `log(AU_IH)`). Choosing 100× vs 1× blind, with no
  reader to check it against, is manufacturing a seam nothing can catch until STAGE 8b lands.
- **`u_star_gap` → its own step.** It is **half of the documented D1 "circular NAIRU" debt**:
  `shock_battery.m:169` records *"production's `u_star_gap` is AR(rho_ustar = 0.97) and STATIONARY;
  the twin's `AU_UBAR` is an exogenous LEVEL with no law at all. ARM B measures the size of that
  mismatch."* Porting it is a **live** change touching 13 `eps_ustar` equivalence legs and both arms
  of the shock battery's NAIRU definition. It is not a cheap AR(1) and must not ride a batch.

---

## §2 THE BATCH — five rows, three blocks, ONE battery

| # | production | `:line` | twin | block | form |
|---|---|---|---|---|---|
| 1 | `s_LB_firms` | `:2845` | `AU_S_LB_GAP` | `financial.mod` | AR(1) + leverage leg, **deviation form** |
| 2 | `s_BBB` | `:2848` | `AU_S_BBB_GAP` | `financial.mod` | AR(1) + leverage leg, **deviation form** |
| 3 | `lfp_star_gap` | `:3450` | `AU_LFP_STAR_GAP` | `supply.mod` | pure AR(1) |
| 4 | `dln_h_star` | `:2720` | `AU_DLN_H_STAR` | `supply.mod` | identity on existing `AU_H_STAR_GAP` |
| 5 | `dln_n_3` | `:2749` | `AU_DLN_N3` | `employment.mod` | identity on existing `AU_DLN_N2` |

**Coefficients, all READ from the compiled production model, never typed:**
`rho_LB_firms = 0.7997`, `kappa_lev_LB = 0.0115`, `rho_BBB = 0.7611`, `kappa_lev_BBB = 0.0191`,
`rho_lfpstar = 0.97`.

⭐ **DEVIATION FORM for rows 1–2, and it is `s_COE`'s precedent in the same file.** Production writes
`(1 - rho)*s_ss + rho*s(-1) + kappa*lev_nfc_gap(-1)`; the twin carries the **gap**, so the
`(1 - rho)*s_ss` anchor drops out exactly, as `AU_S_COE_GAP` (`financial.mod:492`) already does.
⭑ **NO BRIDGE on the leverage leg:** the pin's own `lev_nfc_gap` line records *"NO BRIDGE — production's
`yhat_au` and the twin's `AU_Y_GAP` are both FRACTION"*, so `AU_LEV_NFC_GAP` **is** production's object
and `kappa_lev_*` carries over verbatim.

⛔ **ROW 4 IS PORTED AS AN EQUATION AND DELIBERATELY NOT WIRED.** `dln_h_star`'s twin-side readers
(`AU_ELS_L`) *do* exist, so the reader test classes it USEFUL — but `AU_ELS_L = AU_EFF_L + AU_LSUP_L
+ log(1 - AU_UBAR/100)` and **`AU_LSUP_L` is trend labour supply already in HOURS**. Adding a
trend-hours growth term would **double-count hours**. The equation lands; the wiring does not, and
that is a disclosure, not an oversight.

⛔ **NAME: `au_lfpstar_rho`, NOT `au_rho_lfpstar` — A CHECK D CATCH MADE BEFORE ANY COMPILE.**
`au_rho_lfp` (supply.mod:445, `AU_LFP_GAP`'s own persistence) is a **SUBSTRING** of `au_rho_lfpstar`,
and `au_rho_lfps` / `au_rho_lfpst` fail the same way. **All three blocks in this batch call
`dyn_ols`** (supply.m 3×, financial.m 13×, employment.m 2×), so this was a live hazard, not a
hypothetical. Verified against all **1015** compiled twin names (param + endo + exo), both directions.

---

## §3 PREDICTIONS

| # | prediction | kill |
|---|---|---|
| **P1** | All five land at production's coefficients, asserted to 1e-12 in each block's `.m`. | **KP1**: any assertion fires ⇒ the port is wrong, fix before landing. |
| **P2** | ⭐⭐⭐ **ZERO of 136 equivalence legs change verdict, and `TOTALGAP` stays 99.** All five are INERT ON ARRIVAL — measured, not assumed. | **KP2**: **any leg moves** ⇒ something reads one of them that the reader test said could not. **Investigate before landing; do not explain it after the fact.** |
| **P3** | Check C **COVERAGE 94 → 99**, **UNADJUDICATED 183 → 178**. MINT/DDFORM/SUBST/PARTIAL unchanged. | **KP3**: any other class moves ⇒ a row was mis-adjudicated. |
| **P4** | Check B **unchanged** (100.0 / 99.9 / 33-33 / 0) — none of the five is a belief-companion member. | **KP4**: any movement ⇒ revert. |
| **P5** | Dimensions: **+5 endo**, **+3 exo** (`res_AU_S_LB`, `res_AU_S_BBB`, `res_AU_LFP_STAR`; rows 4–5 are identities and get none), **+5 param**. Aux may also rise — `AU_DLN_N2(-1)` is a new lag. | — |

⛔ **KP0 (stop-list 1):** any gate WALL break — `pilot_gate`, SANE magnitude, nominal bounds, FX
sign/phase, BK/PF.

⭐ **P2 IS THE POINT OF THIS STEP.** Trap 25 says *a ported block can be completely faithful and still
change nothing*, and STEPS E and F ported 50 equations at 1e-12 and moved **zero** of 136 legs. This
step **predicts that outcome in advance and treats any deviation as a kill**, which is the only way an
inert batch can be evidence of anything.

## §4 CONTROLS — each must FAIL structurally

**C1 — THE COEFFICIENTS ARE PRODUCTION'S.** Each block's `.m` asserts its ported values against the
compiled production object to 1e-12. Structural: a failure means the twin and production disagree
about a number neither is free to choose.
**C2 — ⭐ THE INERTNESS IS ASSERTED, NOT ASSUMED.** After `build_joint`, each of the five new LHS
names must appear **as a named equation exactly once** and in **no other equation's body**. ⛔ This
control **fails the moment a later step wires one of them** — which is correct: it converts the
disclosure into something that cannot rot silently, and the step that wires it must retire the row
from C2 deliberately. *Negative control, verified pre-edit: all five names return 0 occurrences in
`consumption_joint.mod` today, so a pass is evidence the port landed rather than evidence it was
always there.*
**C3 — THE DEVIATION FORM IS STILL VALID.** Assert `s_LB_firms_ss == 0.25` and `s_BBB_ss == 0.05`
against the compiled model **and** that neither literal appears in the twin's two new equations. If
production ever gives these spreads a non-constant steady state the anchor stops cancelling, and the
twin would be silently wrong; this control is what says so.

## §5 RUN PLAN
Snapshot `parity/equivalence_legs.csv`. Fresh tags. `run_block_check.sh financial S7J1` →
`supply S7J2` → `employment S7J3` (~1 min each) → full battery `S7J4` → `diff_legs.py` against the
snapshot. Report sections **above** each block's final token (rule 16). ⛔ **ONE MATLAB AT A TIME.**
