# PRE-REGISTRATION — M6 STAGE 7 STEP K: `u_star_gap`, and the STRUCTURAL half of D1

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: e5a18608 (committed) | flags: REGIME=0 COMFX=0 OPS=0 | stamped retroactively 2026-08-29: this document was written in the same session as its step but predates the stamp discipline being applied to it; the model-sha1 is the one that was live throughout that session -->

<!-- twin: endo 282 (aux 64) / orig_endo 218 / exo 104 / param 646 | mod_sha1 43dc36895717 | repo-head: e4cc5365 + dirty | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

**Written BEFORE any edit.** Successor to STEP J. The driver calls this *"the single most valuable
row in the closure"*. Production `dynare/` READ-ONLY.

---

## §1 ⭐⭐⭐ WHAT THE D1 DEBT ACTUALLY IS — measured, and it is NOT what the twin's own note says

`shock_battery.m:169` records the debt as a **convention mismatch**:

> *"production's `u_star_gap` is AR(rho_ustar = 0.97) and STATIONARY; the twin's `AU_UBAR` is an
> exogenous LEVEL with no law at all. ARM B measures the size of that mismatch."*

That is right, but it is only half the story, and the other half changes what this step should do.

**Production's NAIRU reaches real activity through EXACTLY ONE channel:**
```
au_pac.mod:2717   dln_emprate = -(u_star_gap - u_star_gap(-1)) / (100 - u_star_ss);
au_pac.mod:2711   dln_n_star_bar = dln_pop_bar + dln_emprate + dln_lfp_star + ...
au_pac.mod:2468   ln_N_eff = ln_N_eff(-1) + dln_pop_bar + dln_emprate + dln_lfp_star + dln_h_star + g_y;
```
**The twin's is:**
```
supply.mod:303   AU_NSTAR_L = AU_NSUP_L + log(1 - AU_UBAR/100);
supply.mod:306   AU_ELS_L   = AU_EFF_L + AU_LSUP_L + log(1 - AU_UBAR/100);
```

⭐⭐ **THESE ARE THE SAME CHANNEL. MEASURED:** `d log(1 − u/100)/du` at `u = u_star_ss = 4.5` is
**−0.0104712590**; production's `−1/(100 − u_star_ss)` is **−0.0104712042** — a relative difference
of **5.2e-06**. **Production linearises the log at `u_star_ss`; the twin takes the exact log.**

⇒ ⛔ **THE TRANSMISSION IS NOT THE GAP. THE PROCESS IS.** The twin's level formulation is not a
simplification of production's growth formulation — it is the *exact* version of it. What the twin
lacks is that production's NAIRU carries a **stationary AR(0.97) model state** where the twin's is an
**exogenous data trend with no law**.

⭐ **That reframing is what makes this step small and safe rather than large and risky.** The obvious
reading of D1 — *"replace the twin's level formulation with production's growth formulation"* —
would be wrong twice over: it would discard a measured data trend and swap an exact log for a
linearisation.

---

## §2 THE EDIT — additive, and it keeps the data

`supply.mod`:
```
AU_USTAR_GAP = au_rho_ustar*AU_USTAR_GAP(-1) + res_AU_USTAR;   // production :2714, verbatim
AU_UBAR_EFF  = AU_UBAR + AU_USTAR_GAP;                          // ONE place for the concept
AU_NAIRU_REP = au_u_star_ss + AU_USTAR_GAP;                     // production :2726, report-only
```
and the three existing consumers of the NAIRU — `AU_NSTAR_L`, `AU_ELS_L`, `AU_U` — read
**`AU_UBAR_EFF`** instead of bare `AU_UBAR`.

⭐ **WHY `AU_UBAR_EFF` AND NOT THREE SEPARATE EDITS:** the NAIRU is one concept read in three places,
and three independent `AU_UBAR + AU_USTAR_GAP` expressions are three places for a future edit to
diverge. One definition, three readers.
⭐ **THE DATA TREND IS KEPT.** `AU_UBAR` stays exactly what it is — a measured trend of the
unemployment rate. The gap is **added** to it, is **identically zero on history** (SS = 0, shock
unfired), and therefore changes **nothing** about the baseline.
⛔ **THE CIRCULARITY HALF OF D1 IS NOT TOUCHED AND CANNOT BE HERE.** `shock_battery.m` calls it
*"production's defect as much as the twin's: potential output is defined off a gap that is itself
measured against potential"*. This step closes the **convention** half only, and says so.

## §2.1 ⛔ WHAT THIS STEP DELIBERATELY DOES **NOT** DO — the shock definition

`shock_defs.m:34/37` defines the NAIRU shock's two arms **on `AU_UBAR`**: ARM A a permanent level
shift (*"the twin's own convention … the only one available without importing a production
parameter"*), ARM B the same decayed at 0.97 (*"SENSITIVITY, NOT A WALL"*).

**After this step, ARM A's justification is false** — a production-faithful stationary alternative
now exists. ⛔ **AND THE ARMS ARE STILL NOT CHANGED HERE.** Changing the shock definition changes
**what the twin is scored on** for 13 `eps_ustar` legs, and improving a score by changing the test is
the thing ruled against at P67D. **This step lands the structure; the measurement of the mismatch,
and any change to the arms, is a separate step with the principal sighted.**
⭐ **That separation is also what makes P2 below a clean prediction:** nothing fires `res_AU_USTAR`,
so nothing may move.

---

## §3 PREDICTIONS

| # | prediction | kill |
|---|---|---|
| **P1** | `au_rho_ustar = 0.97` and `au_u_star_ss = 4.5` land from the compiled model, asserted to 1e-12. | **KP1**: assertion fires. |
| **P2** | ⭐ **ZERO of 136 legs change verdict; `TOTALGAP` 99, `INSIDE` 12.** `AU_USTAR_GAP` is identically zero on history and **no certified shock fires `res_AU_USTAR`**; ARM A/B still shock `AU_UBAR`, which is unchanged in its own right. | **KP2**: any leg moves ⇒ either the gap is not zero on history, or a certified shock reaches it. **Investigate before landing.** |
| **P3** | Check C **COVERAGE 101 → 103** (`u_star_gap`, `nairu_rep`), **UNADJUDICATED 177 → 175**. | **KP3**: any other class moves. |
| **P4** | Check B **unchanged**. None of the three new states is a companion member of any block. | **KP4**: any movement. |
| **P5** | Dimensions **+3 endo** (`AU_USTAR_GAP`, `AU_UBAR_EFF`, `AU_NAIRU_REP`), **+1 exo**, **+2 param**. | — |
| **P6** | ⭐ WALL 1 unchanged to solver tolerance — the baseline cannot move, because `AU_UBAR_EFF ≡ AU_UBAR` on history. | **KP6**: any WALL 1 leg degrades. |

⛔ **KP0 (stop-list 1):** any gate WALL break.

## §4 CONTROLS — each must FAIL structurally

**U1 — THE COEFFICIENTS ARE PRODUCTION'S**, asserted to 1e-12; and `rho_ustar` asserted **non-zero**
separately, because a dead persistence would mean the state cannot carry a shock at all — a
different failure from a zero history (trap 21).
**U2 — THE HISTORY IS ZERO, AND IT IS THE `== 0` FORM ON PURPOSE.** `AU_USTAR_GAP` must be exactly
zero on history and `AU_UBAR_EFF` must equal `AU_UBAR` on history to 1e-12. ⭐ **The second clause is
the one that protects the baseline**: it is the assertion that this step cannot move WALL 1.
**U3 — ⭐⭐⭐ THE LINEARISATION EQUIVALENCE IS MEASURED IN THE BLOCK, NOT ASSERTED IN PROSE.** Assert
numerically that `d log(1 − u/100)/du` at `u = u_star_ss` equals production's `−1/(100 − u_star_ss)`
to better than 1e-4 relative. **This is the claim the whole step rests on** — that the twin's exact
log already IS production's `dln_emprate` channel — and a claim that load-bearing should be computed,
not believed. It fails structurally if production ever re-specifies `dln_emprate`.
**U4 — EVERY NAIRU CONSUMER READS THE SAME OBJECT.** On **code lines only** (trap 22, paid three
times this session): `supply.mod` must contain `AU_UBAR_EFF` exactly once as a definition and
**no remaining bare `AU_UBAR/100`** outside it. A consumer left on the old object is a silent
half-port. *Negative control, verified pre-edit — and it corrected its own stated number before the edit:*
`AU_UBAR_EFF` returns **0**; `log(1 - AU_UBAR/100)` returns **3** on a whole-file count but **2** on
CODE lines, the third being a comment written at STEP I. ⭐ **The whole-file number in the first
draft of this control was 2, and it was wrong** — trap 22 again, caught this time by running the
count before writing the edit rather than after. Measured on code lines, the NAIRU has **three**
consumers: `AU_NSTAR_L` (:314), `AU_ELS_L` (:317) and `AU_U` (:506).

## §5 RUN PLAN
Snapshot legs. `run_block_check.sh supply S7L1` → full battery `S7L2` → seal `S7L3` →
`diff_legs.py`. Report section **above** the final token (rule 16).
