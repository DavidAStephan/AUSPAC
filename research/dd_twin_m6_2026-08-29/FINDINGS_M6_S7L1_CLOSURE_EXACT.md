# FINDINGS — M6 STAGE 7 **STEP L1**: four exact closure rows, and a defect class no guard could see

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin AFTER: `endo 289 (aux 64) | orig_endo 225 | exo 105 | param 649`, `mod_sha1 99994a817467` | repo-head: e4cc5365 + DIRTY | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

**Pre-registration:** `PREREG_M6_S7L1_CLOSURE_EXACT.md`, written before any edit.
**Rows:** `cf_ibm_gap` `:2387` · `x_gap` `:2964` · `ln_IB_star` `:2593` · `dln_lfp_star` `:2723`
**Result:** all four landed. **COVERAGE 103 → 106** (28.1 %), PARTIAL 55 → 56, UNADJUDICATED 175 → 171.
**Cost:** **zero** leg verdicts, **zero** peak quarters, **zero** sign flips on 136 legs.
**Sealed:** two full batteries (`S7L1B`, `S7L1C`), token blocks identical apart from the tag, seal
artefacts verified fresh by mtime and abort count (trap 33), `equivalence_legs.csv` bit-identical.

---

## §1 THE HEADLINE — the prediction held, and one number in it did not

| # | pre-registered | measured | |
|---|---|---|---|
| **P1** | ZERO of 136 legs change **verdict, sign or peak quarter** | `verdict` **0 changed**, `twin_q` **0 changed**, **0 sign flips**; 16 legs moved in value, worst **relative 4.4e-07** | ✅ |
| **P2** | `endo 285→289`, `orig_endo 221→225`, `param 648→**650**`, exo 105, aux 64 | `endo 289`, `orig_endo 225`, exo **105**, aux **64** — but **`param 649`** | ⛔ **refuted on one number** |
| **P3** | Check B MEAN(LIVE) unchanged 100.0 / 99.9, sign 33/33, missing 0 | unchanged | ✅ |
| **P4** | `au_mining_tar_const` re-estimates **bit-identically** | `-9.8334055238` before and after, all ten printed decimals | ✅ |
| **P5** | COVERAGE 103→106, PARTIAL 55→56, UNADJ 175→171 | exactly that | ✅ |
| **P6** | TOTALGAP 99, INSIDE 12, DEFECT 33, UNPORTED 66 | exactly that, all at pin | ✅ |

⭐ **THE WHOLE TOKEN BLOCK DIFFERS FROM THE PREVIOUS BATTERY IN ONE LINE** — the PF
terminal-condition fixed point, `4.366e-10 → 4.293e-10` (wall reads `relres`, 7.9e-15). Every
other token across 27 reports is character-identical.

---

## §2 ⛔⛔⛔ THE FINDING: A PORTED EQUATION CAN REACH THE JOINT MODEL AS AN **EXOGENOUS ZERO**, AND EVERY GUARD PASSES

This is the step's real content, and it was found by **walking into it**.

`cf_ibm_gap` was ported into `mining.mod`: a `var` declaration, a named equation, a history, four
controls. The block check ran. **Abort counter `0/0`. `MINING BLOCK: PORTED`. Check B
`MEAN(LIVE) 100.0 % / 99.9 %`, sign 33/33, missing 0.** Everything green.

And `AU_CF_IBM_GAP` had arrived in `consumption_joint.mod` **inside the `varexo` block** — because
its equation name was missing from `mining.m`'s `cherrypick(...)` list, so `aggregate()` never
carried the equation across. **A ported state, simulated as an exogenous zero.**

⛔ **MEASURED AT THE TIME, BEFORE FIXING IT:** Checks **F, X, V and D all PASSED and not one of
them named it.** Check F could not, because its Section F1 reads only the twelve belief-core
states — and this is a *live* state. That is Check F's own founding gap, one level further out:
the guard asks *"can the twin move the states its h multiplies?"* and nothing asked **"did the
twin's own ported equations reach the model that simulates them?"**

⭐ **CLOSED: `check_frozen_states.py` SECTION F3.** Every variable a block `.mod` gives a LAW to
must be ENDOGENOUS in the joint model. Currently **224 block-determined variables, 0 leaked**.
Ratcheted (`LEAK | <var> | DELIBERATE | <why>`) because a deliberately-unshipped block law is
legitimate — the insulated belief VAR, a perceived companion law balancing a rename pair.

⭐⭐ **AND ITS NEGATIVE CONTROL RUNS ON EVERY INVOCATION, NOT BEHIND A FLAG.** NC2 injects the
exact historical defect into a *copy* of the liveness sets and requires the same expression that
computes `leaked` to surface it. A detector whose only evidence is that it reports zero is
indistinguishable from a detector that cannot report anything.

⇒ **The four rows of this step were all checked against F3 before the battery.** The other three
cherrypick lists were audited the moment the first one failed, rather than after making the same
mistake three more times.

---

## §3 ⭐⭐ A PORT CAN **REMOVE** A LIVE NAME — and that is why P2 missed

`theta_ibm` (0.9949) was the twin's **folded** mining elasticity. Production has no such
parameter: it has `cf_ibm_gap = (1 - s_rent_m)*pcom_level` and then
`ib_m_hat = theta_ibm_cf*(cf_ibm_gap/100) + …`. The unfold gives the twin production's two names.

**`theta_ibm` still exists** — as the coefficient of the **belief** law (`mining.mod`'s
`AU_IB_M_O`, an `esat_mining` eqtags member = production's `var_ib_m`). But that law is
**deliberately not cherrypicked**, so `theta_ibm` **no longer reaches the joint model**:

> `648 + au_s_rent_m + au_ibm_cf_load − theta_ibm = 649`, not 650. (`au_g_ib` was already live
> from `exports`/`supply`, so declaring it in `business_inv.mod` added nothing.)

⛔ **NOTHING PREDICTED THAT, AND NO GUARD CAUGHT IT.** It surfaced when the **cold `run_pilot`
probe aborted** inside `dd_twin/parity/tot_parking.m:148` on `pval('theta_ibm')` — **WALL T3, a
live wall, whose premise an edit in another file had silently invalidated.** A second dependant,
`pf_gates_twin.m`'s W3d, would have followed.

⭐ **Both recomposed as `au_ibm_cf_load*(1 - au_s_rent_m)`, and the wall's number is unchanged:**
`WALL T3 long-run elasticity dlog(IB_M)/dlog(PCOM) = 0.994900 vs the IMPOSED theta_ibm = 0.994900`.

⭐ **THE UNFOLD IS BIT-EXACT IN IEEE-754, NOT EQUAL-TO-TOLERANCE.** `(1 - au_s_rent_m)` is exactly
`0.5`; multiplication by `0.5` is exact (a halving); and `nearest(1.9898)/2 == nearest(0.9949)`
because the rounding grid on `[1,2)` is exactly twice that on `[0.5,1)`. `mining.m` asserts it
with `==`, **not a tolerance** — a tolerance would hide a genuine re-scale. **P4 is the empirical
confirmation:** `au_mining_tar_const` re-estimated to `-9.8334055238`, unchanged.

⚠ **THE GENERAL LESSON — Check V's mirror image.** Check V catches *a live parameter with no
provenance tag*. Nothing catches *a parameter that **stopped** being live while artefacts still
read it*. Two did. **Candidate guard, not built in this step** (recorded, §7).

---

## §4 THE FOUR ROWS, AND WHY EACH IS INERT FOR A **DIFFERENT** REASON

| row | twin object | relation | why it moves nothing |
|---|---|---|---|
| `cf_ibm_gap` | `AU_CF_IBM_GAP` | **PORT** | a **bit-exact unfold** of a compiled constant (§3) |
| `x_gap` | `AU_X_GAP` | **PARTIAL** | the ECM's EC term, **named instead of inline** — the same expression |
| `ln_IB_star` | `AU_IB_STAR_L` | **PORT**, INERT | accumulates a term that is **identically zero** (`au_hyst_lam = 0`), and is unwired |
| `dln_lfp_star` | `AU_DLN_LFP_STAR` | **PORT**, INERT | exact difference of a state that is **zero on history**, and is unwired |

⭐ **`ln_IB_star` IS THE ROW WORTH HAVING, AND THE REASON IS A MEASUREMENT.** Before it,
**`AU_DLN_IB_STAR_BAR` was read by NO equation in the joint model** — three occurrences (var
declaration, name tag, own LHS) and **zero as a regressor**. A live declared state carrying
production's own coefficients with no consumer: **Check J's class, one level up, inside the twin,
where neither production's Check J nor the twin's Check F looks.** This gives it its production
reader.

⛔ **`x_gap` LANDS `PARTIAL`, NOT `PORT`, AND THE REASON IS ENTIRELY UPSTREAM.** `ln_x_eq → AU_X_O`
is pinned **SUBST** (the twin substitutes `gamma_x_w*AU_S_GAP` for production's spine-blocked
price-competitiveness LEVEL). That difference is non-zero, so by §4's rule it propagates. **Naming
a gap does not close a substitution and is not scored as if it did.**

⭐ **THE GRAMMAR CONSTRAINT WAS CHECKED, NOT ASSUMED.** Rule 12 would have **refused** the `x_gap`
substitution in a PAC host — Dynare recognises the EC term structurally. `AU_EXP_ECM` carries no
`pac_expectation` and no growth-neutrality correction: production's export equation is a plain ECM
and so is the twin's. Verified in `exports.mod`'s header *and* in the compiled joint model.

⛔ **`dln_lfp_star` IS PORTED AND DELIBERATELY NOT WIRED,** for exactly the reason `dln_h_star`
gives one row up, as the driver said to check first. `AU_ELS_L = AU_EFF_L + AU_LSUP_L +
log(1 − AU_UBAR_EFF/100)`, and **`AU_LSUP_L` is already trend labour supply in hours** —
participation × population × hours. Wiring it would **double-count participation**.

---

## §5 ⛔ WHAT WENT WRONG — three failures, all mine, all caught by running

1. ⛔ **THE CHERRYPICK LEAK** (§2). Fixed; guard built; other three blocks audited immediately.
2. ⛔ **MY OWN CONTROL ABORTED THE BLOCK ON A CORRECT PORT** — supply C6 asserted
   `count(AU_DLN_LFP_STAR) == 2`; the true unwired count is **3** (declaration, name tag, LHS).
   ⭐ **This is run-rule 26 exactly: I ran the PRE-edit counts and then wrote the POST-edit
   expectation from a draft.** ⭐ **The fix was not to re-number it but to make it STRUCTURAL**:
   every code line mentioning the name must be one of the three shapes an unwired port has. A
   count is a bookkeeping fact about layout; what the port claims is that *no other equation reads
   this state*, and that is what is now asserted. A reformat cannot break it and a wiring cannot
   slip past it.
3. ⛔⛔ **A BLOCK CHECK PASSED ON A WARM DBASE WHILE THE COLD PILOT DIED** (run-rule 17, the STEP H
   lesson repeated). `business_inv.m` read `dbase.AU_DLN_IB_STAR_BAR` **above** the line that
   creates it; `run_block_check.sh` loads a warm `dbase_updated` in which the previous run had
   already stored it. The cold pilot aborted on `dseries::subsref: Unknown public method`.
   ⭐ **The audit that followed found the SAME defect waiting in `exports.m`** — `AU_X_O` is not in
   the cold dbase at all (`build_dbase.m` has zero references to it); it does not exist until the
   `dyn_ols` above has estimated `au_exp_tar_const` and written it back. **Fixed before it could
   cost a second battery**, and the cold `run_pilot` probe (~3 min, run-rule 20) confirmed both.

⚠ **A FOURTH, DISCLOSED AND NOT A DEFECT:** the first battery ran under tag `S7L1`, for which
**stale `S7L1_{block,checkB,joint}.log` files from 18:16 already existed** (a previous session's
block check). `run_step.sh`'s final abort grep globs `${S}_*.log`, so a re-used tag mixes two runs'
logs into one token block. **Measured: those three files contain zero `ABORTED` strings**, so the
token block was honest — but the seal runs use fresh tags (`S7L1B`, `S7L1C`) and the hazard is
recorded. **Run-rule 4 is about more than concurrent MATLAB processes.**

---

## §6 ⭐⭐ THE FIFTH ABSENCE CLAIM DISSOLVED — `tau_CIT_gap`, and this one was **already live**

Acting on driver §2.4's standing instruction (*"check every remaining `DATA`-blocked row the same
way, before scoping anything as impossible"*), the one live `DATA:` claim left in
`coverage_map_pin.txt` was `ib_hat`'s: *"⚠ `tau_CIT_gap` remains a `DATA:` blocker (0.49 % of |h|)"*.

Production's law, `au_pac.mod:3371`:

```
tau_CIT_gap = rho_tau_CIT*tau_CIT_gap(-1) + alpha_tau*yhat_au(-1) + eps_tau_CIT
```

SS = 0, three drivers — its own lag, the aggregate output gap, its own shock — and **no data
whatsoever**. It is the **identical law shape** to `tau_GST_gap` and `tau_PAYG_gap`, at the **same
`alpha_tau = 0.05`**, both of which the twin already ports.

⭐⭐ **AND THIS ONE IS STRONGER THAN THE PREVIOUS FOUR: THE OBJECT IS NOT MERELY PORTABLE, IT IS
ALREADY LIVE.** STEP E landed `AU_TAU_CIT_GAP` in `fiscal.mod:582` at `au_rho_tau_CIT = 0.94` and
`au_cit_ygap = 0.05` — production's compiled values exactly — and fiscal's `b_G` leg reads it. The
note simply outlived its cause.

⇒ **What is actually missing is a different thing with a different owner.** `tau_CIT_gap` is not
one of the twin's **fifteen** belief-core states, so `h_pac_ib_nm_var_tau_CIT_gap_lag_1 =
−0.0006340072` (**0.49 % of `ib_nm`'s `sum|h|` = 0.128279**) has no twin counterpart. That is a
**belief-core membership decision**, not a data blocker. ⭐ Check B already shows it honestly as
part of `ib_nm`'s ~1 % shortfall rather than hiding it. **Pin corrected; claim withdrawn.**

---

## §7 ⚖ RECORDED, NOT DONE

1. ⚖ **A GUARD FOR THE MIRROR OF CHECK V** — *a parameter that stopped being live while artefacts
   still read it*. Two dependants of `theta_ibm` broke; both were found by a crash, not a guard.
   The test is cheap (`pval(...)` call sites vs the live parameter set) and MATLAB-free.
2. ⚖ **THE RESIDUAL 4.4e-07.** [stated] verdicts, peaks and signs are unchanged; 16 legs moved in
   value, worst relative 4.4e-07 (absolute ~1.9e-10). [inferred] this is solver-path noise from a
   larger Jacobian, not a channel: the moves are **spread across four shocks and unrelated blocks**
   (`govt_consumption`, `imports`, `policy_rate`, `real_exchange_rate`) rather than concentrated in
   the four blocks touched, 120 of 136 legs are bit-identical, and the PF terminal fixed point
   moved in the same run. ⭐ **MEASURED BY THE SEAL RUN: `equivalence_legs.csv` is BIT-IDENTICAL
   across the two batteries**, so the residue is **deterministic** — a property of the changed
   model, not run-to-run nondeterminism. That rules out one of the two candidate explanations and
   leaves the Jacobian-path reading standing; it still does not *prove* it.
3. ⚖ **`dln_k` IS HELD BACK TO L2, DELIBERATELY** (prereg §5). It is the one "small" row that is
   **not** an identity: production writes a **log-linearised** PIM at BGP weights, the twin writes
   the **exact level** PIM, two-stock, with a **state-dependent I/K** where production fixes it at
   `delta_k + g_y/100`. That is **§2.5 / trap 39's exact shape** — production linearises, the twin
   is exact — and the driver's own generalisation says **measure whether the forms are equivalent
   before deciding which is the gap.** It does not belong in a tranche whose headline prediction is
   "nothing moves".
4. ⚖ **No ratchet re-pinned, in either direction** (G7). The three failing per-block sub-ratchets
   (§2.3) are untouched; Checks Z(36)/U/W remain failing exactly as inherited.
