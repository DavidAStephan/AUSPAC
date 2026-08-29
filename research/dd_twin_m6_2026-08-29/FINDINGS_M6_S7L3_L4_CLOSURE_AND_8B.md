# FINDINGS — M6 **STEPS L3 / L4a / STAGE 8b TRANCHE 1**: the closure closed, a false PORT corrected, and 8b scoped

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin AFTER: `endo 296 (aux 64) | orig_endo 232 | exo 105 | param 650`, `mod_sha1 81c2819b66fc` | repo-head: 662c0e94 + DIRTY | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

Three linked pieces of work. **Two carry no model change at all** and by run-rule 10 get no battery.

| step | what | model change | COVERAGE |
|---|---|---|---|
| **L3** | the last two closure rows, `pQ_level_nm_cyc` and `ln_QN_cyc` | **none** — both REFUSED | 107 → 107 |
| **L4a** | four pin adjudications that unblock STAGE 8b | **none** | 107 → 107 (−1, +1) |
| **8b-1** | wave 0's five portable rows | five equations | **107 → 112** |

---

## §1 ⛔ L3 — THE LAST TWO CLOSURE ROWS ARE REFUSALS, AND THE GROUND IS IMPOSSIBILITY

The one-hop closure's last two genuinely-useful rows both **inherit a substituted input**, and in both
cases production's object **cannot be constructed from the twin's panel**:

| row | production's object | why it cannot be built |
|---|---|---|
| `pQ_level_nm_cyc` `:2220` | de-drifted **non-mining VA deflator** | the twin's panel has **no VA deflator** — `AU_PQ` is `au_cpi`, a CPI (a stated DATA blocker) |
| `ln_QN_cyc` `:2371` | de-drifted **five-way VA-weighted potential** | the twin has a **two-way** split and no non-market, agriculture or dwellings VA — the absence `PD-1` was withdrawn over |

⭐ **THE DOCTRINE THAT DECIDED IT WAS ALREADY IN THE PIN.** The `ln_QN → AU_YSTAR_L` note argues the
identical case one level up: *"a level accumulated from a substituted growth rate is substituted
too — it is NOT DDFORM, because DDFORM requires the QUANTITY to be reproduced."* Both rows are
de-drifted transforms of exactly those substituted objects, so both are **SUBST**.

⛔ **AND BUILDING THEM WOULD HAVE BREACHED §8.** Writing `AU_PQ_CYC` on the twin's CPI is
*constructing a new object as a substitute for a missing one*, which the programme forbids — and it
would have had no consumer either way: the twin's `AU_PQ` host error-corrects to `AU_PQ_TARGET`, not
to a de-drifted level, and the only other production reader is `ln_x_eq`, where the twin already
substitutes `gamma_x_w*AU_S_GAP` under the §1.-169 ruling.
⭑ **These are IMPOSSIBILITIES, not preferences**, which is the only ground a row may record. The pin's
own `pQ_level_nm` note had already called this row's half of the trade object *"unreachable"*.

⭐⭐ **WHERE `ln_QN_cyc`'s COUNTERPART ACTUALLY LIVES, MEASURED.** Production uses it in exactly one
place — `c_hat`'s income term `(ln_QN_cyc(-1) − ln_QN_g(-1) − phi_fo*w_qn_m*ln_QN_m_cyc(-1))/norm_c_inc`
— and **the twin carries that whole composite** as `AU_HH_YPOT = exp(AU_YSTAR_L)*(1 −
phi_fo_w_qn_m*AU_QNM_CYC) − w_nm_g*AU_G`, term for term at production's own values:
**`phi_fo_w_qn_m = 0.0826 = phi_fo*w_qn_m = 0.7 × 0.118` exactly**, and `w_nm_g = 0.577098` is
production's compiled value. The twin writes the composite in **levels** where production de-drifts.
⇒ the concept is present; the de-drifted scalar is not, and building one would add a state with no
consumer. Wiring is ruled out separately — that is **G24 / `beta_ct`**, still open, still refused.

⭐ **THE CLOSURE IS NOW CLOSED.** Re-measured: **33 rows, 8 USEFUL — and all four remaining USEFUL
rows are §3.2's documented traps.** No genuine useful row is left in it.

---

## §2 ⛔⛔ L4a — A `PORT` CLAIM THAT WAS FALSE, AND A `PORT` ROW THAT WAS NEVER PINNED

Scoping STAGE 8b showed its 44 unadjudicated rows were gated by **four external blockers, three of
which were the driver's own traps.** Clearing them was an **adjudication** job, not a porting one.

### 2.1 `ln_lambdaN → AU_PROD_TR` was pinned `PORT`. It is `SUBST`. **COVERAGE −1.**

The line read, in full: `labour-augmenting productivity trend`. A bare one-line `PORT` claim with no
argument — exactly the shape the pin's own header warns about (*"A NAME MATCH IS A HYPOTHESIS, NOT A
MAPPING"*). Tested against the pin's own definition of `PORT` — *the twin carries THE SAME OBJECT
with production's coefficients* — it fails on **every clause**:

1. Production's law is `ln_lambdaN = rho_lambdaN*ln_lambdaN(-1) + (1−rho_lambdaN)*ln_lambdaN_LR`, an
   **AR(0.95) toward a random walk** on two shocks. The twin's `AU_PROD_TR = AU_YSTAR_L − AU_NSTAR_L`
   is an **ex-post accounting identity with no parameter and no shock**.
2. **`rho_lambdaN = 0.95` has no twin counterpart at all** — the string `lambdaN` occurs **zero**
   times in `consumption_joint.mod`.
3. **They are read in different blocks for different purposes.** Production's enters the **CES** as
   labour augmentation, `(ln_N_eff + ln_lambdaN)`; the twin's CES carries **no labour-augmenting term
   whatsoever**, and `AU_PROD_TR` feeds the **wage and price** block (the ULC term in `AU_PQ_O`, the
   wage target `AU_W_O`, the real-wage gap `AU_RW_L`).

⭐ **The Stage-7 driver's own trap list already said so** — *"add SUBST, not COVERAGE … porting
re-litigates a settled substitution"* — while the coverage pin still said `PORT`. **The two records
disagreed and the pin was the wrong one.** Downgraded, with the two siblings (`ln_lambdaN_LR`,
`dln_lambdaN`) adjudicated `SUBST` on the same evidence.

### 2.2 `dln_pop_bar → AU_DPOP_BAR` is a genuine `PORT` that had never been pinned. **COVERAGE +1.**

Production `:3332`: `dln_pop_bar = rho_pop*dln_pop_bar(-1) + eps_pop_bar`. Twin: `AU_DPOP_BAR =
au_n_dpop_rho*AU_DPOP_BAR(-1) + res_b_dpopbar`, and **`au_n_dpop_rho = 0.5579` is production's
compiled `rho_pop = 0.5579` exactly.** Form for form, value for value.

⭐⭐ **WHY IT WAS MISSED IS THE USEFUL PART, AND IT IS A DISTINCTION WORTH KEEPING.** The driver's trap
list called it *"already correctly present, pinned with a proof from both files"* and told the reader
**not** to port it — but that proof lives in **`twin_structure_pin.txt`** (Check X's S3 entry), **not
in the coverage pin.** **"Already present" and "already adjudicated" are different facts**, the trap
list conflated them, and so a real coverage row sat `UNADJUDICATED` while a warning told successive
readers to leave it alone.

⇒ Net COVERAGE **unchanged at 107** across the two corrections — one claim withdrawn, one earned.

### 2.3 What the adjudications bought

**30 of 8b's 44 rows became reachable, in 6 waves; 14 remain blocked — and 11 of those hang off one
simultaneous cycle**, `yhat_nmk_dem` ↔ `ln_Q_nmk_dem` ↔ `dln_Q_nmk_dem`, the knowledge-services
demand block. ⭐ **That cycle, not any missing row, is the keystone of the rest of 8b.**

---

## §3 ⭐⭐ STAGE 8b TRANCHE 1 — AND THE SCOPING'S REAL RESULT: **8b IS MOSTLY NOT A PORTING JOB**

Of wave 0's **13** rows, only **five** are ports. The other **eight** need sector VA objects the twin
does not have — the pin's own `dln_y_star` note says it: *"a two-way mining/non-mining split and NO
non-market, agriculture or dwellings-VA objects."* ⇒ **the bulk of STAGE 8b is model-building, not
porting**, and this tranche takes only the part that is genuinely a port.

| row | twin | |
|---|---|---|
| `ln_K_m` `:2410` | `AU_KM_L` | mining capital level, accumulated from the ported `AU_DLN_KM` |
| `ln_K_dw` `:2528` | `AU_KDW_L` | dwelling capital level, from the ported `AU_K_DW_G` |
| `dln_y_star_dw_rep` `:2535` | `AU_DLN_YSTAR_DW_REP` | one line; `au_kappa_qh = 0.95` READ |
| `yhat_nonfarm` `:3143` | `AU_YHAT_NONFARM` | `au_w_qn_ag = 0.0213` already live, now **re-asserted** |
| `ln_Q_div` `:3129` | `AU_Q_DIV_L` | the divisia expenditure measure — see below |

**Measured:** COVERAGE **107 → 112** (29.7 %), UNADJUDICATED 164 → 159, `endo 291 → 296`,
`param 649 → 650`, `aux` and `exo` unchanged. **Zero leg verdicts, zero peaks, zero sign flips;
worst relative move 1.04e-10.** The whole token block differs from the previous sealed battery in
**one line** — the dimensions.

⛔⛔ **`ln_Q_div` IS NOT `AU_YHAT_DOM + drift`, AND THAT SHORTCUT IS THE WHOLE RISK OF THE ROW.** The
two sum the same seven expenditure growths and the same three inventory deltas — but `yhat_dom`
carries government consumption at `(1 − w_nm_g)*w_gc`, **the market-input slice only**, where
`ln_Q_div` carries the **full `w_gc`**. That asymmetry is production's own economics, and the
`yhat_dom` pin note already records it. Writing the shortcut would drop it **silently — no count
moves, no gate moves.** ⭐ Control C3 asserts, on code lines, that the government term is `au_w_gc`,
that `au_w_nm_g` does **not** appear in the equation, and that the equation is not written in terms
of `AU_YHAT_DOM` at all.

⛔ **All five are ported UNWIRED** — every production reader (`ln_QN_m`, `ln_QN_dw`, `dln_y_star_dw`,
`yhat_div`, `ln_Q_nonfarm`) is itself unadjudicated and in a later wave.
⛔ **`ln_pot_trend` is deferred again, and its stated reason has NOT expired**: the driver defers it on
a unit class that cannot be settled until its readers (`ln_QN_m`, `ln_QN_nmk`, `ln_QN_dw`) exist.
None is in this tranche and nothing here reads it.

---

## §4 ⛔ WHAT WENT WRONG

1. ⛔⛔ **I EDITED A BLOCK FILE WHILE ITS BATTERY WAS RUNNING.** `supply_block_report.txt` was written
   at 22:18:53; my `supply.m` edit landed at **22:19:07** — fourteen seconds later. The running
   battery therefore used the **previous** `supply.m`.
   ⭐ **The edit was `fprintf` text only** — no equation, no parameter, no history, no cherrypick — so
   no number could change and that run's leg diff is sound. **But I did not seal on it.** A fresh
   pair was run on the final files instead, and the racing run was kept only as a measurement.
   ⭐ **Run-rule 6 says guards, greps and pin edits belong off the critical path. It does not cover
   `.m` edits, and it should: a block file is an INPUT to a running battery, not an artefact of it.**
   Killing the run was rejected as the worse option — a half-written artefact set is exactly the
   stale-diff hazard rule 2 exists for.
2. ⚠ **THE SAME DECAYED CLAIM LIVED IN THREE ARTEFACTS AND STEP L1 CORRECTED TWO.** *"`lfp_star_gap`'s
   only production reader is `dln_lfp_star` — UNADJUDICATED, STAGE 8b"* appeared in `supply.mod`, in
   `coverage_map_pin.txt` **and** in `supply.m`'s report `fprintf`. L1 fixed the first two; the third
   kept printing the false claim into the block report until this step.
   ⭐ **Trap 23's real shape is not that a claim decays, but that it decays in every copy
   independently** — and the copy in generated output is the one a reader is most likely to believe.

---

## §5 ⚖ THE REST OF 8b — SCOPED, NOT DONE

1. **The `nmk` simultaneous cycle** (`yhat_nmk_dem` ↔ `ln_Q_nmk_dem` ↔ `dln_Q_nmk_dem`) gates 11 of
   the 14 blocked rows. It must be ported **as a block**, not row by row — a macro model is not a DAG.
2. **`ln_N_nmk` remains the best-evidenced row in the programme** (§1.-192): the twin's aggregate
   employment host has no non-market leg, and that is the **measured** reason a spending increase
   raises unemployment in the twin (`eps_g`: certified −0.385, twin +0.142). ⛔ **G12 still holds** —
   expect Tier C `BLOCKED`; land Tier A/B and score it on those two legs.
3. **Eight of wave 0's thirteen need sector VA objects that do not exist** — agriculture, non-market
   and dwellings VA, and sector wage inflation (`pi_w_m`, `pi_w_nmk`). That is a data and modelling
   question, not a port.
4. **`dln_wdr` / `ln_wdr` left UNADJUDICATED** on §1.-190's standing refusal — not re-opened.
5. **`dln_k_nm` is where STEP L2's named hazard lands**: production reaches non-mining capital by
   **subtracting** mining from an aggregate, and the twin already has it **directly** as `AU_KB_NM`.
   Whoever ports it must choose, and must not leave both live.
6. **No ratchet re-pinned** (G7). Z(36)/U/W fail exactly as inherited.
