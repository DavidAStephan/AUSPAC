# DECISION RULE — M5 STEP D: `yhat_nm`, THE LARGEST REMAINING SUBSTITUTION IN THE TWIN

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: f291f1c96d92 | repo-head: 25793b62 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Pre-registered under `WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md` **P3.a**, **before any edit**.
Follows M5 STEP B+C (§1.-186, `00289825`). Production READ-ONLY, never run, never written.

---

## §0 WHY THIS IS THE NEXT STEP, AND THE PRIZE IS MEASURED NOT ARGUED

⭑⭑⭑ **`UP-yhat_nm` IS THE LARGEST SINGLE SUBSTITUTION LEFT, AND IT SITS IN THE FIRST SLOT OF EVERY
h-VECTOR.** Production's LIVE `yhat_nm` (`:2278`) is read by **three `pac_expectation_*` equations**
(`:2127` `pac_c`, `:2207` `pac_pQ_nm`, `:2395` `pac_ib_m`) through `h_pac_*_var_yhat_nm_lag_1`. The
twin fills that slot with **`AU_Y_GAP`** — its **AGGREGATE** output gap — where production uses its
**NON-MINING MARKET** gap. Disclosed at `belief_core_decl.inc:20-21` (*"production's is the
NON-MINING market gap, the twin's is the AGGREGATE gap. M3 replaces it"*) and never paid.

**The weight, read from production's frozen literals `[stated]`:**

| block | `sum|h|` | `h[yhat_nm]` | **share** |
|---|---:|---:|---:|
| `pQ_nm` | 0.29927 | +0.078815 | ⭑ **26.34 %** |
| `ih` | 0.25878 | +0.064574 | ⭑ **24.95 %** |
| `n_nm` | 1.07462 | +0.160350 | **14.92 %** |
| `ib_nm` | 0.12828 | +0.013740 | **10.71 %** |
| `c` | 0.18272 | +0.016344 | **8.94 %** |
| `ib_m` | 0.13001 | +0.000000 | 0.00 % |

⭑ **It is newly buildable, and M5 STEP B+C is what unblocked it.** `yhat_dom` (`:3110`) needs
`dln_ig` — built at STEP B+C — and `iv_ag` (`:3117`) needs `yhat_ag_gap`, also built at STEP B+C.
**Every remaining input already exists.**

⭑⭑ **AND THE SPLIT IS CLEAN — NO BELIEF-LAYER CHANGE, NO RE-MINT.** The joint model defines
`AU_Y_GAP = log(AU_YER) - AU_YSTAR_L + res_AU_Y_GAP` (`consumption_joint.mod:1591`), i.e.
production's LIVE `yhat_au` identity; the belief core's own `AU_Y_GAP` law is **not cherrypicked**.
⇒ **one twin name is doing two jobs**, and the fix is the **Zimic split** already used for
`yh_ratio_hat` at §1.-178. Both objects are LIVE; the twin simply lacks `yhat_nm`.

---

## §1 ⛔ AN OMISSION IN M5 STEP B+C, FOUND WHILE SCOPING THIS, AND IT IS WHY THE TWO ARE ONE STEP

`au_pac.mod:3156` is
`yhat_nm_dem = ln_Q_nm_dem - w_qn_nm*ln_QN_nm - kappa_mqc*qn_m_abs **+ w_qn_nm*eps_q**;`

⛔ **I dropped the `+ w_qn_nm*eps_q` term when I ported it** (`supply.mod`, `AU_YHAT_NM_DEM`,
committed `00289825`). It is not a coefficient error and it does not move any deterministic IRF
already measured — the twin simply has no `eps_q` shock on the demand gap. **But it is a real gap
in the port and it is recorded against my own landed step, not buried.**

⭑⭑⭑ **AND IT IS THE REASON STEP D IS ONE UNIT.** `yhat_nm` (`:2278`) carries `+ eps_q` and
`yhat_nm_dem` (`:3156`) carries `+ w_qn_nm*eps_q` — **the SAME shock, at a fixed relative loading**.
Giving `AU_YHAT_NM` a residual of its own while `AU_YHAT_NM_DEM` has none would lose a
correlation production imposes by construction. **One residual, two loadings, restored together.**

---

## §2 THE CHANGE, IN FULL — additive, plus one restored term

⛔ **UNITS: FRACTION throughout**, the twin's convention, with the visible `/100` on every `g_*`
drift. Production's equations are homogeneous of degree one in that scaling, so every coefficient
ports **1:1** — the §1.-186(5) result, applied rather than re-derived.

All in `dd_twin/blocks/supply.mod` / `supply.m`, alongside the M5 STEP B+C block.

| # | twin object | production | note |
|---|---|---|---|
| D1 | `AU_IV_STOCK` | `iv_stock` `:3113` | `(1-lambda_iv)·(-1) + psi_iv·AU_Y_GAP(-1) + res`; `lambda_iv = 0.2553`, `psi_iv = 0.1978`. Reads the twin's LIVE aggregate gap — production's `yhat_au`, the correct object here |
| D2 | `AU_IV_GAP` | `iv_gap` `:3115` | first difference of D1 |
| D3 | `AU_IV_AG` | `iv_ag` `:3117` | `chi_ivag·(w_qn_ag − chi_xag·eta_xag·w_x·w_x_ag_val·ag_xag_c)·AU_YHAT_AG_GAP`; **`AU_YHAT_AG_GAP` is M5 STEP B+C's** |
| D4 | `AU_IV_M` | `iv_m` `:3119` | `chi_ivm·(…)·AU_QM_GAP + chi_ivmcap·(…)·AU_QNM_CYC`; ⚠ `chi_ivmcap = 1`, **not** the 0 its own comment calls the default — **read the value, not the comment** |
| D5 | `AU_YHAT_DOM` | `yhat_dom` `:3110` | the expenditure sum. ⭑ Government enters at `(1−w_nm_g)·w_gc` — the **market-input slice only** — and `w_gi` at full weight, which is production's asymmetry (§1.-185/`SCOPING_M5_STEP_B.md` §4.2) arriving a second time |
| D6 | `AU_YHAT_NM` | `yhat_nm` `:2278` | `rho_ynm·(-1) + (AU_YHAT_DOM − w_ib·w_ib_m·dln_ib_m + res)`; `rho_ynm = 0.3` |
| D7 | **`AU_YHAT_NM_DEM` gains `+ au_w_qn_nm·AU_EPS_Q`** | `:3156`'s `+ w_qn_nm·eps_q` | §1 — **the SHARED shock**, one carrier and two loadings |
| D8 | `AU_EPS_Q` | production's `eps_q` | ⛔ **ADDED AT IMPLEMENTATION.** The first attempt put ONE residual directly into BOTH equations and `pilot_gate` **aborted**: the twin's `calibrateresiduals` enforces a strict one-residual-per-equation map (*"Each residual should appear in only one equation"*). **That is a real constraint of the dd/PF container, not a defect in the port.** A one-line carrier `AU_EPS_Q = res_AU_EPS_Q`, read by both at production's loadings, expresses production's structure exactly — the `AU_S_GAP_LAG`/`AU_I_GAP_LAG` one-line-identity idiom (§1.-181(4)) applied to a shock rather than a lag. |

⛔ **THE EXPECTATION SLOT IS *NOT* REPOINTED IN THIS STEP.** `AU_YHAT_NM` is built **inert** —
nothing reads it — exactly as M5 STEP A built `AU_QN_NM_L`. **The repoint is STEP E**, measured on
its own, because it is the change that moves every IRF and it must not be confounded with a build.
⭑ *§1.-78's "never two at once", and this milestone's own STEP A → STEP B+C pattern.*

---

## §3 NUMBERED PREDICTIONS

| # | prediction | instrument |
|---|---|---|
| **P1** | the joint model gains **exactly 6** endogenous (D1–D6) and **1** exogenous ⚠ **MEASURED 7 endo / 2 exo** — D8's carrier and `res_AU_IV_STOCK`, neither foreseen when this was written; recorded, not restated | `build_joint` count line |
| **P2** ⭑⭑⭑ | **EVERY EXISTING IRF LEG IS UNCHANGED.** D1–D6 are a one-directional recursive appendage that **nothing reads**, and D7 adds a residual with **no realisation on any certified shock path**. Predicted **0 verdict changes, 0 sign flips, 0 peak-quarter changes** across 136 legs, every move **inside its own solver floor**. ⚠ NOT predicted *bit*-identical — M4 STEP A's KILL-2 stands: bit-identity is a LINEAR control and this model is nonlinear | `diff_legs.py` |
| **P3** | every ported coefficient equals production's to **1e-12** | block report |
| **P4** | Check B **unchanged in every block** — this step does not touch the belief layer, and the slot is not repointed | Check B |
| **P5** | Check F's frozen set stays **2** and every SHARE is unchanged | Check F |
| **P6** | Check C COVERAGE **rises by exactly 6** (41 → 47); `yhat_nm_dem`'s row is **upgraded** from `PARTIAL` to `PORT` once `eps_q` is restored | Check C |
| **P7** ⭑ | `sd(AU_YHAT_NM)` is **FRACTION class** — within a factor of 10 of `sd(AU_Y_GAP) = 0.010046`, **not** 100× it | block report |
| **P8** | `pilot_gate` **ALL PASS**; guards end at their post-§1.-186 state (`B/S/V/L/R/T/F` PASS, `X` 2, `C` commit-request, `U/W/Y/Z` pre-existing) | full sweep |
| **P9** | ⛔ **Neither `TOTALGAP` nor `INSIDE` is re-pinned**, whatever they do | Check Z |

### ⛔ KILL CLAUSES
1. **KILL-1 — P2 fails.** Any existing leg moves outside its own solver floor ⇒ the appendage is
   **not** disconnected, something reads it that I did not find ⇒ **revert**.
2. **KILL-2 — a ported coefficient is not production's to 1e-12** ⇒ revert.
3. **KILL-3 — a leg SIGN FLIPS.** Disclosed at the top of the record and adjudicated explicitly.
4. **KILL-4 — Check B's MEAN(LIVE) moves, or Check F's frozen set or any SHARE moves** ⇒ this step
   touched the belief layer, which it must not ⇒ revert.
5. **KILL-5 — P7 fails** (`AU_YHAT_NM` lands ~100× off `AU_Y_GAP`'s scale) ⇒ a unit error ⇒ revert.
6. **KILL-6 — BK/PF fails to solve, or `pilot_gate` loses a wall** ⇒ revert.
7. **KILL-7 — the identity cannot invert on history** (WALL 1 above 1e-6) ⇒ **the equation and the
   history disagree**, §1.-186(6)'s lesson repeating ⇒ fix the history, do not weaken the wall.

### ⚠ WHAT WOULD **NOT** BE A KILL
`TOTALGAP`/`INSIDE` moving (P9). `AU_YHAT_NM` having no reader — **that is the design**, and P2 is
the test of it. The `UP-yhat_nm` substitution **remaining in place** — paying it is STEP E.

---

## §4 WHAT THIS STEP DOES **NOT** DO
⛔ It does **not** repoint the expectation slot (STEP E) or delete `UP-yhat_nm`.
⛔ It does **not** claim `AU_YHAT_NM` reproduces production's `yhat_nm` **path** — the inputs are the
twin's own and no production run exists to compare against.
⛔ It does **not** touch `AU_Y_GAP`, its identity, or anything that reads it.
⛔ It does **not** re-estimate (M8), re-pin any ratchet, or address Checks U/W/I.

## §5 NON-NEGOTIABLES
Production **READ-ONLY, never run, never written**. **No re-estimation.** **No object substituted
for a missing one.** Comparator bands are WARNINGS; gate walls BLOCK. Claims marked `[stated]` /
`[inferred]`. **Record a kill as fully as a landing, and report what got WORSE as prominently as
what improved.** Never commit, push, branch or stash unless the principal asks.
