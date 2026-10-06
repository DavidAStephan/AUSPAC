# DECISION RULE — M6 STAGE 3: LABOUR AND SLACK, AND G4 PAID (THE OKUN RETIREMENT)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1(joint): 97d21e03af3c | repo-head: ceb43f45 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

Pre-registered under `research/model_build/dd_twin_port/WORKFLOW_dd_twin_M6_STAGES_3_TO_8.md` §3.1 and the standing
workflow's P3.a, **before any edit**. Follows §1.-191 (`ceb43f45`). Production is READ-ONLY,
never run, never written. Gates **G1–G14 taken at their defaults**; **G4 is paid here**.

⚠ **NEW TWIN NAMES PROPOSED BELOW ARE WRITTEN WITHOUT BACKTICKS ON PURPOSE.** Check R requires a
backticked `AU_*` to exist in the compiled twin object; a proposed name does not yet. Trap 9's
prescribed fix is to REPHRASE, not to pin, so they are named in plain prose until they compile.

---

## §0 STATE VERIFIED BEFORE STARTING — every §0 row of the driver re-measured, none stale

| | driver says | measured now | verdict |
|---|---|---|---|
| repo head | `80a10c95` | **`ceb43f45`** | ⚠ the driver's own stamp is one commit stale — it was written *before* the commit that carries it. Corrected here. |
| Check C | COVERAGE 50/377 = 13.3 %, SUBST 15, PARTIAL 21, DDFORM 13, UNADJ 278, PORTABLE 15 | identical | ✅ |
| Check B | MEAN(LIVE) 98.4 / REPRODUCED 98.3 / sign 32-32 | identical | ✅ |
| Check F | frozen 2 (`AU_G_GAP`, `AU_PI_M`) | identical | ✅ |
| ratchets | TOTALGAP 101 (pin 99), INSIDE 10 (pin 12) | identical | ✅ |
| guards | B/C/F/L/R/S/T/V PASS; X 2 OPEN; Y 1 HIT; U/W/Z FAIL | identical | ✅ |
| pin expiries (trap 7) | — | `twin_claims_pin.txt` carries **two** SUPERSEDED rows (`AU_QN_NM_L`, `AU_YHAT_NM`), **both already re-adjudicated on schedule**; **no live expiry** | ✅ nothing due |

Tree clean at start.

---

## §1 ⛔⛔ THREE CORRECTIONS TO THE DRIVER, MADE BEFORE ACTING ON IT

### 1.1 ⛔⛔ THE DRIVER MISATTRIBUTES THE `DDFORM` ROW. `ln_N_star` IS **NOT** ADJUDICATED.

§3.1's work-list says of `:2605` `ln_N_star`: *"check `DDFORM` first — it is a trend+cycle
recomposition and is already adjudicated `DDFORM` against the twin's raw level. Do not
re-adjudicate it as a build."*

**Measured `[stated]`:** `coverage_map_pin.txt:170` adjudicates **`ln_N`** (`au_pac.mod:2608`,
`ln_N = ln_N_star + ln_n_level`) as `DDFORM`. `ln_N_star` (`:2605`,
`ln_N_star(-1) + dln_n_star_bar + g_pop`) is **UNADJUDICATED** in the inventory and appears
nowhere in the pin. **The trend+cycle recomposition is `ln_N`, not `ln_N_star`.**

⭑ And the correct class for `ln_N_star` is **not** `DDFORM` either: the pin's own §"NOT DDFORM"
block rules that *"the trend/cycle decomposition is precisely what dd discards, so there is no
quantity to point at. Marking them DDFORM would turn the class into the escape hatch it was built
not to be."* The twin's `AU_NSTAR_L` is an **exogenous data trend**, not an accumulation of a
modelled `dln_n_star_bar`. ⇒ `ln_N_star` adjudicates **SUBST**, and this rule does that.

### 1.2 ⛔ `s_COE` (`:2838`) IS RE-SEQUENCED TO STAGE 5, WITH THE REASON

The driver assigns it to STAGE 3. Its **only** reader in production is `i_COE` (`:2851`), which
the driver itself assigns to **STAGE 5**. Porting it now would add a state that nothing in the
twin reads — the wired-but-weightless class this programme guards against, manufactured on
purpose. **It moves to STAGE 5 and the stage map's arithmetic is corrected in the findings, not
silently.** (STAGE 3 25 → 24 rows; STAGE 5 30 → 31.)

### 1.3 ⚠ `h_gap` IS A LEAF IN PRODUCTION TOO, AND THAT IS WHY IT IS SAFE TO LAND

Reader closure computed from the inventory `[stated]`: `h_gap` is read by **zero** production
equations. Porting it inert is therefore **faithful**, not a defect — the twin reproduces
production's own inertness. The same test is what re-sequences `s_COE` out (its production
reader exists) and what blocks six others below (their production readers are STAGE 8).

---

## §2 ⚖ THE SCOPE RULE THIS STAGE ADOPTS, AND WHY IT IS NOT SCOPE-CUTTING

> ⭑⭑⭑ **A PRODUCTION EQUATION IS PORTED IN THE STAGE WHERE ITS TWIN-SIDE READER EXISTS. PORTING
> IT EARLIER MANUFACTURES A CHECK-J STATE AND BUYS A COVERAGE POINT WITH NO ECONOMICS BEHIND IT.**

Applied to the driver's 24 STAGE-3 rows, from the reader closure `[stated]`:

| production row | readers in production | verdict this stage |
|---|---|---|
| `:2684` `u_gap` | 14 | ⭐ **PORT — G4, the spine** |
| `:2731` `lfp_gap` | 2 (`u_gap`, `u_meas_rep`) | ⭐ **PORT** — its reader lands in the same step |
| `:2736` `h_gap` | **0** | ⭐ **PORT** — leaf in production too (§1.3) |
| `:3447` `h_star_gap` | 2 (`dln_h_star`, `h_gap`) | ⭐ **PORT** — `h_gap` is its twin-side reader |
| `:2714` `u_star_gap` | 2 (`dln_emprate`, `nairu_rep`) | **SUBST** vs the twin's NAIRU object (§3.3) |
| `:2726` `nairu_rep` | 0 | **SUBST** vs the same object (§3.3) |
| `:2743` `dln_n_1` | 1 | **PORT BY ADJUDICATION** — no code (§3.4) |
| `:2746` `dln_n_2` | 1 | **PORT BY ADJUDICATION** — no code (§3.4) |
| `:2749` `dln_n_3` | 0 | **UNADJUDICATED** — the twin uses the object but names no equation (trap 4) |
| `:2605` `ln_N_star` | 1 | **SUBST** (§1.1) |
| `:3450` `lfp_star_gap` | 1 (`dln_lfp_star`) | **BLOCKED — STAGE 8** |
| `:2717` `dln_emprate` | 10, all sector/trend | **BLOCKED — STAGE 8** |
| `:2720` `dln_h_star` | 9, all sector/trend | **BLOCKED — STAGE 8** |
| `:2723` `dln_lfp_star` | 10, all sector/trend | **BLOCKED — STAGE 8** |
| `:2711` `dln_n_star_bar` | 1 (`ln_N_star`) | **BLOCKED — STAGE 8** |
| `:2468` `ln_N_eff` | 2 (`ln_ib_level_nm`, `ln_QN_nm`) | **BLOCKED — STAGE 8** |
| `:2667` `ln_lambdaN_LR` · `:2673` `dln_lambdaN` · `:2676` `dln_prod` · `:2679` `dln_ulc` | 1 / 9 / 3 / 1 | ⭐ **S3.3, its own measured step** (§4) |
| `:2691` `pv_u_gap` | 1 (`i_10y`) | **BLOCKED — STAGE 5** (the twin has no `i_10y` term-structure block; `AU_I10Y_GAP` is a reduced form) |
| `:3375` `wt_H_real_gap` · `:3380` `tr_H_real_gap` | 4 / 5 | **BLOCKED — STAGE 7** (`tr_H_real_gap` reads `tau_G`, `tau_G_res`) |
| `:2449` `pi_w_m` · `:2452` `pi_w_nmk` | | **BLOCKED — G12, STAGE 8**, exactly as the driver predicts |
| `:2838` `s_COE` | 1 (`i_COE`) | **RE-SEQUENCED — STAGE 5** (§1.2) |

⇒ **4 new equations, 5 adjudications, 12 named blockers, 1 re-sequenced, 1 left unadjudicated.**
Under **G14** that is a `PARTIAL` stage with every blocking object NAMED, which is what G14 asks
for — not a stage cut short.

---

## §3 THE WORK, EXACTLY

### 3.1 ⭐ G4 — RETIRE THE TWIN-NATIVE OKUN FOR PRODUCTION'S IDENTITY

**What is there now** (`dd_twin/blocks/supply.mod:369`), a reduced form with **no production
counterpart at all**, its two coefficients ESTIMATED by `dyn_ols` in `supply.m`:

    AU_U_GAP = au_u_rho*AU_U_GAP(-1) - au_okun*AU_Y_GAP + res_AU_U_GAP

**What production writes** (`au_pac.mod:2684`): `u_gap = -ln_n_level + phi_lfp*lfp_gap`,
`phi_lfp = 0.5` `[stated, model_facts]`.

**The bridge, VISIBLE and stated rather than folded into a coefficient.** Production's `u_gap`,
`ln_n_level` and `lfp_gap` are all **FRACTION**; the twin's `AU_U_GAP` is **PERCENT** and must
stay so — `AU_UBAR` is percent, `check_belief_fidelity.py`'s `BRIDGE_CONST` already carries
`u_gap: x100`, and every h-vector in the joint model was minted against that convention. **A unit
change here would be a 100× error across thirty-two belief loadings.** So the ported identity
carries one explicit `100*`.

**`ln_n_level`'s twin counterpart is production's own identity, not a new construction.**
`au_pac.mod:2608` writes `ln_N = ln_N_star + ln_n_level`, so `ln_n_level ≡ ln_N - ln_N_star`
**by production's own algebra**. The twin has both halves already: `AU_N` (endogenous, the
employment PAC host) and `AU_NSTAR_L` (exogenous trend employment). A named twin equation
AU_N_LEVEL = log(AU_N) - AU_NSTAR_L makes the object explicit instead of inlining it.

⚠⚠ **AND IT IS A DISCLOSED AGGREGATION, NOT AN IDENTITY MATCH.** Production *determines*
`ln_n_level` at `:2196` as a **four-sector VA-weighted composite** (`ln_n_level_nm`, `ln_N_nmk`,
`ln_N_m`, `ln_N_ag`); three of those four are G12/STAGE-8 quasi-industries. The twin's single
aggregate host stands in for the composite. ⇒ `:2194` `ln_n_level` adjudicates **SUBST**, and
`:2684` `u_gap` adjudicates **PORT** — the equation is reproduced term for term; one of its
inputs is a substituted object, and saying which is which is the whole point of the two classes.

### 3.2 THE TWO DATA GAPS — ⭑ AND THE DRIVER'S CLAIM THAT THEY ARE ONE LINE EACH IS **VERIFIED**

`dd_twin/data/build_dbase.m:414-415` already runs `detrend_cyc` on `log(participation_rate_sa)`
and `log(avg_monthly_hours_per_worker_sa)` and **keeps only the trend**. The gap is the residual
of that same decomposition. Measured `[stated]`, on the twin's own 132-quarter grid:

| proposed twin state | production row | n | mean | sd | linear trend |
|---|---|---:|---:|---:|---:|
| AU_LFP_GAP | `:2731` `lfp_gap` | 132 | −0.00050 | **0.00747** | **+0.000003 /q** |
| AU_H_GAP | `:2736` `h_gap` | 132 | +0.00082 | **0.00729** | −0.000044 /q |

⭑ **Both are trendless to three decimal places over the sample**, which matters because §1.-189's
whole finding was about a ported constant meeting a trending twin object. **These two do not have
that problem, and it was measured rather than hoped.** Both are FRACTION, matching production.

Laws ported verbatim, `[stated]` from `model_facts`:
`rho_lfp = 0.85`, `alpha_lfp_u = −0.15`, `rho_h = 0.7`, `alpha_h_y = 0.5`, `lambda_h = 0.1`,
`rho_hstar = 0.9`.

⚠ **`lfp_gap` reads `u_gap(-1)`, which is FRACTION**, so the twin's leg carries a visible `/100`
on `AU_U_GAP(-1)` — the same bridge every other consumer of that state already carries.
⚠ **`h_gap` reads `yhat_au(-1)` — the AGGREGATE output gap**, i.e. the twin's `AU_Y_GAP`, and
**NOT** the object M5 STEP E repointed to. The driver says so and it is correct: `au_pac.mod:2736`
writes `alpha_h_y*yhat_au(-1)`.

**AU_H_STAR_GAP carries a ZERO history and that is faithful, not a shortcut.** Production's
`h_star_gap` is a pure AR(1) on `eps_hstar` with SS 0 and no data behind it; on history, with the
shock unfired, it IS zero. Its residual is therefore zero by construction and the EC leg in
AU_H_GAP collapses to `−lambda_h*AU_H_GAP(-1)` on history — which is exactly what production's
does. **Written out and asserted rather than dropped** (trap 11).

### 3.3 THE NAIRU PAIR — SUBST, NOT A BUILD, AND IT MAKES AN EXISTING DEBT VISIBLE

`supply.mod`'s own header already records the twin's NAIRU as **NOT STRUCTURAL** — `AU_UBAR` is a
full-history two-sided HP(1e5) trend of the unemployment rate, ported verbatim from
`data/build_u_meas_rep_observable.m`, and carried as a **NAMED DEBT**. Production's counterpart is
the pair `u_star_gap` (AR(0.97) on `eps_ustar`, pp) + `u_star_ss = 4.5` reported as `nairu_rep`.

⛔ **Building AU_NAIRU_REP would ship a SECOND NAIRU object, identically 4.5 on history, unrelated
to the one every slack equation in the twin actually reads.** That is a coverage point bought with
a duplicate. ⇒ **both rows adjudicate `SUBST` against `AU_UBAR`**, which converts a debt that has
been invisible in the coverage number since M1 into a counted, named substitution. One twin object
serving several production rows in different classes is already the pin's own idiom
(`coverage_map_pin.txt:170` says so of `AU_N`).

### 3.4 TWO FREE PORTS BY ADJUDICATION — `dln_n_1`, `dln_n_2`

`dln_n` (`:2362`) is **already** `DDFORM` against `AU_N` (`coverage_map_pin.txt:173`): production
writes `(ln_n_level − ln_n_level(-1)) + g_pop`, the twin's `AU_N` is the raw level and its host is
a growth law, so `dln_n ≡ diff(log(AU_N))`. Then, **by substitution into production's own lag
chain**, `dln_n_1 = dln_n(-1) ≡ diff(log(AU_N(-1)))`, which is `employment.mod`'s existing
`AU_DLN_N1` **verbatim**; and `dln_n_2 = dln_n_1(-1)` is its `AU_DLN_N2 = AU_DLN_N1(-1)`.
⇒ **`PORT`, no code.** `dln_n_3` has **no named twin equation** — the host reads `AU_DLN_N2(-1)`
inline — and **an object the twin HAS is not an equation the twin REPRODUCES** (trap 4), so it
stays `UNADJUDICATED`.

---

## §4 S3.3 — THE PRODUCTIVITY CHAIN, DELIBERATELY A SEPARATE MEASURED STEP

`ln_lambdaN_LR → ln_lambdaN → dln_lambdaN → dln_prod → dln_ulc` (`:2667`–`:2679`).

⭑⭑⭑ **THE FINDING THAT MAKES THIS WORTH DOING IS ALREADY VISIBLE FROM THE READER CLOSURE:
the twin's wage curve reads the WRONG OBJECT for production's `dln_prod`.** `wages.mod` loads
`au_w_prod_sr*diff(AU_PROD_TR)`, and `AU_PROD_TR = AU_YSTAR_L − AU_NSTAR_L` is *measured* trend
productivity built from data. Production's `dln_prod` is `dln_lambdaN` — **labour-augmenting
technical progress, a pure shock process with no data behind it.** `wages.mod`'s own header even
says *"production's `dln_prod` IS the labour-augmenting TREND (`dln_lambdaN`, :2676), not measured
productivity"* — and then loads measured productivity anyway.

⛔ **SO PORTING IT IS NOT COSMETIC: IT REPLACES A LIVE, TRENDING REGRESSOR IN THE WAGE PHILLIPS
CURVE WITH ONE THAT IS ZERO ON HISTORY AND INERT UNDER EVERY SHOCK THE BATTERY FIRES.** Production
is the same way — its `dln_prod` moves only on `eps_lambdaN_LR`/`eps_gprod`, neither of which the
twin's battery fires — so the *faithful* port makes the leg inert.

⇒ **S3.3 lands only if S3.1+S3.2 clear the battery**, and it is scored on its own pass so the two
are never confounded. `dln_ulc`'s reader `pQ_level_nm` is STAGE 4 and `rw_gap` is STAGE 5, so
`dln_ulc` itself is expected `BLOCKED` even if the chain lands.

---

## §5 ⚖ PREDICTIONS — pre-registered, each falsifiable, each with the number it will be judged on

**P1 [pre-measured, §3.2]** AU_LFP_GAP and AU_H_GAP land with **132 finite observations each**,
`sd` 0.00747 / 0.00729, `|trend| < 1e-4 /q`. *Fails if the aligned series is short or trending.*

**P2 [pre-measured]** The rewritten `AU_U_GAP` history **correlates +0.9406** with the retired
Okun's, with **`sd` ratio 1.2759** and `max|Δ| = 1.0643 pp`. ⭑ And the difference is not noise:
regressing it on the algebraic prediction `−100*(1−phi_lfp)*lfp_gap` gives **corr +0.9868, residual
`sd` 0.0636 pp** — i.e. **the twin's two labour data sources (the manual panel's employment and the
labour panel's LF/participation/NAIRU) agree with production's identity to 0.064 pp**, which was
not guaranteed and is the strongest single piece of evidence that this port is admissible.
*Fails if corr < 0.85 or the sd ratio leaves [1.15, 1.40].*

**P3** After inversion, `res_AU_U_GAP` is **≤ 1e-10 max abs** — the identity is residual-free on
history **because the history was repointed to it** (trap 2). *Fails if the residual is material,
which would mean the history and the equation disagree.*

**P4 ⭑ THE INFORMATIVE ONE.** `sd(AU_U_GAP)` rises **1.276×** while every consumer's coefficient
is unchanged, so the slack channel gets ~28 % louder into the Taylor rule, the wage curve, the
consumption target and thirty-two h-loadings. **Predict ≥ 40 of the 136 certified legs move by
more than 1 %, with ZERO sign flips.** *A sign flip is CONTENT under G6, not a kill — but it
refutes P4 and must be reported as a refutation, not absorbed.*

**P5** BK/determinacy holds and `pilot_gate` keeps every wall. ⚠ **This is the genuinely uncertain
one**: `AU_U_GAP` stops being a smooth backward AR(1) state and becomes a **contemporaneous
identity in `AU_N`**, which is itself a forward-looking PAC host. Production runs exactly this
loop, so the prior is that it holds; the twin's container is not production's.

**P6** `TOTALGAP` and `INSIDE` move. **Neither is re-pinned, in either direction (G7).**

---

## §6 ⛔ KILL CLAUSES — and they are gate walls, not scores

* **KILL-1** `pilot_gate` loses a wall: WALL 1 identity inversion > 1e-6, SANE magnitude
  (`|yhat_au| < 2 %`, `|s_gap| < 5 %`), nominal bounds (`pi_au < 0.15`, `pi_w < 0.50`), the FX
  sign/phase legs, or BK/PF fails to solve. ⇒ **G4 is reverted WITHIN this stage** and the
  refusal is recorded with the wall that broke and its number.
* **KILL-2** P3 fails: `res_AU_U_GAP` is material after the repoint. ⇒ the history and the
  equation disagree and the step is wrong — fix the history, do not widen the tolerance.
* **KILL-3** The aligned AU_LFP_GAP has fewer finite observations than `AU_U_GAP` does. ⇒ the new
  state would shorten every derived estimation range in the block (the §1.-75 symptom, whose error
  message names neither the block nor the series).
* ⛔ **NOT a kill, by G6/G2:** a worse leg, a larger `TOTALGAP`, a sign flip, a broken non-gate
  guard, a comparator band. **Disclosed, never tuned away, never re-pinned.**

---

## §7 ⭑ THE CONTROL, AND IT MUST **FAIL**

> **CONTROL C1 — THE HISTORY REPOINT IS LOAD-BEARING.** Compute `calibrateresiduals` for
> `AU_U_GAP` **twice**: once with the history repointed to the identity (the shipped case), and
> once with the history left on the retired Okun's `AU_U − AU_UBAR` while the equation is the new
> identity. **The second MUST return a residual of `sd` ≈ 0.389 pp — three orders of magnitude
> above the first — and it must be shown, not asserted.** If both come back near zero, the
> repoint did not reach the inversion and every downstream number in this stage is measuring
> nothing. *This is driver trap 2 turned into an instrument: it is the failure mode that broke
> WALL 1 twice, and the only way to know it did not happen again is to make it happen on purpose.*

⚠ **A control confirmed by the guard's overall verdict is not confirmed** (driver §4.3). C1 is
judged by its **own printed residual figures**, in the block report, side by side.

---

## §8 ORDER OF EXECUTION

1. Snapshot `dd_twin/parity/equivalence_legs.csv` (driver §4.5).
2. Edit `build_dbase.m` (two new series + the repointed `AU_U_GAP`/`AU_U` histories), `supply.mod`
   (four new equations, the Okun retired), `supply.m` (retire the `dyn_ols` Okun estimate, add the
   ported constants with 1e-12 asserts, run control C1, extend the cherrypick list).
3. ⛔ **FULL PILOT, not a block check** — driver §4.4: a `build_dbase.m` change cannot reach
   `run_block_check.sh`, which loads the `dbase_updated.mat` the *previous* block wrote.
4. Poll for the `.done` token, **never the exit code** (§4.1); confirm the after-image is newer
   than the snapshot before believing any diff (§4.2).
5. `diff_legs.py` on **leg verdicts**, never totals (§4.5).
6. S3.3 only if 3–5 are clean, scored on its own pass.
7. Adjudications into `coverage_map_pin.txt`; regenerate the inventory; Check C.
8. Full guard sweep; battery **twice** at the stage boundary (§4.9); `FINDINGS_M6_STAGE3.md`;
   append `m6_run_ledger.txt`. **Leave the tree dirty. Do not commit.**
