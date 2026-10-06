# PRE-REGISTRATION — M6 STAGE 7 STEP G: THE `c_hat` LIVE-TARGET INCOME-COMPOSITION WIRING

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: endo 275 (aux 63) / exo 100 / param 632 | mod_sha1 400c7573e58a | repo-head: f1c94ba3 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

Driver `research/sessions_archive/NEXT_SESSION_PROMPT.md` §3.1–§3.2. **Written BEFORE any edit.**
Successor to STEP H (§1.-200). Production `dynare/` READ-ONLY and untouched.

⭑ **STATE CORRECTION to the driver's §0:** it says *"repo head `6928a6c0` + an UNCOMMITTED
STEP D+E+F tree"*. STEPS D/E/F/H are now **committed and pushed at `f1c94ba3`** at the
principal's instruction, and Check I blocked the first attempt (§0 below).

---

## §0 WHAT THE COMMIT COST, BECAUSE IT IS A MEASUREMENT

`documentation/rdp/sections/S02_overview.tex` had been corrected to `220 / 82 / 552` **at STEP D
on this same day**, and STEPS E, F and H then landed 54 more rows behind it. Check I blocked the
commit; live is `275 / 212 / 63 / 100 / 632`. ⭐ **Fourth consecutive vintage the gate caught and
the in-file warning did not.** Corrected and recorded in the file's own comment.

---

## §1 ⚖ THE G22 RULING I AM TAKING, AND UNDER WHAT AUTHORITY

`M6_LONG_RUN.md` §2 stop-list item **3**: *"A RULING §1 DOES NOT COVER. Record it as a new gate
row with a proposed default, take the default, continue — and only stop if taking it would be
irreversible or would touch `dynare/`."* G22 has a proposed default (§3.2 option **(C)**), taking
it is reversible, and it does not touch `dynare/`. ⇒ **proceed.**

⭐ **BUT THE MEASUREMENT SAYS THE DEFAULT MAY NOT BE NEEDED, AND P1 IS THE TEST.** See §2.

---

## §2 ⛔⛔⛔ FOUR MEASURED CORRECTIONS TO THE DRIVER, ALL FOUND BEFORE EDITING

### 2.1 ⭐⭐⭐ THE FOUR PROPENSITIES SUM TO **EXACTLY 1.0**, NOT 0.98

Driver §3.1: *"the aggregate loading on `yh_inc_agg` is `−(beta_cl + beta_ct + beta_cp + a_c_w) =
**−0.9800**`, which is worth asserting explicitly."* Measured from the compiled model:

```
beta_cl 0.5134840981707649 + beta_ct 0.273475702191506
      + beta_cp 0.0937084573942923 + a_c_w 0.11933174224343678
      = 1.0        (1 - sum = 0.0, bit-exact)
```

⇒ the aggregate loading is **−1.0**, and this is not a rounding difference — it is an
**ADDING-UP RESTRICTION**. Production's P1/F3 recomposition is a pure **TILT**: it re-weights the
*composition* of household income without changing its *level*. If all four income gaps and
`yh_inc_agg` move together by `x`, the block contributes **exactly zero**.

⭐ That restriction is the step's negative control, and it fails **structurally** (trap 26). Net
tilt loadings against the normalised `w_sav` shares (L 0.758037, T 0.130288, P 0.111675):

| leg | own weight | income share | **net tilt** |
|---|---|---|---|
| `wt_H_real_gap` | 0.513484 | 0.758037 | **−0.244553** |
| `tr_H_real_gap − tr_H_fisc` | 0.273476 | 0.130288 | **+0.143188** |
| `prop_H_real_gap` | 0.093708 | 0.111675 | **−0.017967** |
| `wealth_gap` | 0.119332 | — | **+0.119332** |

### 2.2 ⛔⛔ THE API CONSTRAINT DOES **NOT** BIND HERE — IT IS THE WRONG EQUATION

Driver §3.1: *"Each new regressor must therefore be a **declared component** of the consumption
target block."* **It must not, and it must not be one.** The constraint governs the equation
defining the **`target`** (`AU_HH_TARGET`, `consumption.mod:452`). STEP G wires the **LIVE**
target `AU_HH_TARGET_tmp` (`:479`), a plain endogenous variable renamed at cherrypick — which
**already carries two non-component states**, `AU_YHAT_NM` and `AU_U_GAP` (`:486`), precisely
because `pe_c_ygap`/`pe_c_ugap` were removed as components (`:285–295`). **[stated]**

⛔ And making them components would be **self-defeating**: a `component` must appear in the
*belief* target equation, which is exactly what §3.1's own Zimic-split paragraph forbids.

### 2.3 ⭐ THE **HOST** LEGS ARE ALL DEAD — STEP G IS THE TARGET ALONE

Production's `ln_c_level` (`:2134`) carries the same states again:
`b_HtM*(wt_H_real_gap − yhat_au) + b_HtM_tr*(…) + b_HtM_pr*(…) + alpha_c_w*wealth_gap`.
Measured: **`b_HtM = b_HtM_tr = b_HtM_pr = alpha_c_w = 0`**, all four exactly. ⇒ the host needs
nothing, and `ln_c_level` is already `PORT`. The driver did not mention them; had they been live
this would have been a two-equation step. **[stated]**

### 2.4 ⛔⛔⛔ THE BUILD-ORDER CYCLE IS REAL IN **DATA** BUT MAY NOT BIND — AND §3.2's OPTION LIST MISSES WHY

Driver §3.2: *"`dyn_ols` **parses the `.mod`** (rule 11), so `consumption` cannot compile past its
first call without those histories."* Measured, before editing:

- `consumption.m:45` loads **`dbase.mat`** — the COLD data bridge. **Every other block loads
  `dbase_updated.mat`** (`fiscal.m:5`, `supply.m:7`, `financial.m:7`). ⇒ `consumption` is the one
  block that is *structurally cold* and can never see a later block's series, warm run or cold.
  **This also means rule 17's warm-vs-cold hazard cannot bite this block** — provided I add no
  `dbase.<new state>` read, which is the design below.
- The six states are **absent from `dbase.mat` (104 vars)** and **present in
  `dbase_updated.mat` (252 vars)**. Verified.
- The states enter **only** `AU_HH_TARGET_LIVE`, which `consumption.m` never evaluates
  (`equation.evaluate` is called on `AU_HH_TARGET`, the belief target, `:318`) and `dyn_ols`
  never estimates (`:253`, on `AU_HH_OCOR_TARGET` alone).

⇒ **HYPOTHESIS: no history is needed and no second pass is needed.** Declared `varexo` and
resolved against `fiscal`'s live law at aggregation — the *established idiom*: `fiscal.mod`
already declares `AU_HH_COR`, `AU_HH_OCOR_L`, `AU_IH`, `AU_PH_GAP` as `varexo` while they are
endogenous elsewhere, and `consumption.mod` itself already reads a **lagged** `varexo`
(`AU_Y_GAP(-1)`, `:429`). **P1 is the test and K1 is its kill.**

---

## §3 ⭐ A FIFTH FINDING, PRE-EXISTING AND **NOT** STEP G's TO FIX — THE ONE-LAG SEAM

Production's `c_hat` (live `:2140` **and** companion `aux_consumption.mod:231`) reads **every**
gap regressor at `(-1)`. The twin's `AU_HH_TARGET` reads them **contemporaneously**
(`:452–453`), while its income anchor `AU_HH_OCOR_L` carries `log(AU_HH_YPOT(-1))` — production's
own timing. ⇒ inside one equation the anchor matches `c_hat(t)` and the gap legs match
`c_hat(t+1)`. For the **belief** target that is API-forced (a `component` appears bare)
**[inferred]**; the **live** target inherited it by mirroring. It is **undisclosed in the `.mod`**
— no comment found by grep.

⭑ **STEP G's choice: the four new legs are written at `(-1)`, production-verbatim**, matching the
equation's *anchor* leg. Fixing the pre-existing legs is a separate live change with IRF
consequences and is **not taken silently inside a port step** — raised as **G23**.

---

## §4 THE EDIT — exactly this and nothing else

**`consumption.mod`**
1. `varexo` += `AU_WT_H_REAL_GAP AU_TR_H_REAL_GAP AU_PROP_H_REAL_GAP AU_YH_INC_AGG AU_TR_H_FISC AU_WEALTH_GAP`.
2. `parameters` += `beta_cl beta_ct beta_cp au_c_w`, placeholder defaults only.
3. `AU_HH_TARGET_LIVE` gains, in **rule-12 additive form** (never `p*(A−B)`):
```
+ beta_cl*AU_WT_H_REAL_GAP(-1)   - beta_cl*AU_YH_INC_AGG(-1)
+ beta_ct*AU_TR_H_REAL_GAP(-1)   - beta_ct*AU_TR_H_FISC(-1)  - beta_ct*AU_YH_INC_AGG(-1)
+ beta_cp*AU_PROP_H_REAL_GAP(-1) - beta_cp*AU_YH_INC_AGG(-1)
+ au_c_w *AU_WEALTH_GAP(-1)      - au_c_w *AU_YH_INC_AGG(-1)
```
4. ⛔ **`AU_HH_TARGET` (the belief target) is NOT TOUCHED.** Zimic split: production's
   `h_pac_c_var_wt_H_real_gap_lag_1 = 0` (verified) and `zero_loaded_verdicts.txt` records the
   seam as `EXPECTED`.

**`consumption.mod` / `consumption.m` — the CHECK D RENAME.**
⛔⛔ **`a_c_w` is a SUBSTRING of this block's own `alpha_c_wb`.** Dynare's OLS parser resolves
parameter nodes by `strfind` (Check D's founding defect), and `consumption.m` **calls `dyn_ols`**,
so shipping the production name would have been the M6 STAGE 5 crash again, in the one block that
still estimates. Twin name: **`au_c_w`** — verified collision-free against all 632 compiled twin
parameters, as are `beta_cl`/`beta_ct`/`beta_cp`. **Caught by running the pair test before the
edit, not after.**

**`consumption.m`** — values READ from `model_object.json` (never typed), `set_param_value`, the
assertions of §5, and the report section (**above** the final token, rule 16).

---

## §5 PREDICTIONS — falsifiable, with kills

| # | prediction | kill |
|---|---|---|
| **P1** | The block **compiles, mints and cherrypicks with no `dbase` history** for the six states ⇒ the driver's cycle does **not** bind and **G22 needs no second pass**. | **K1**: block or pilot aborts on a missing series ⇒ the cycle is real; implement §3.2 option **(C)** with the cold=warm test, re-run. |
| **P2** | **Check B is BIT-UNCHANGED**: MEAN(LIVE) 99.9 %, sign 33-33, missing 0. The belief core is not touched. | **K2**: any Check B movement ⇒ the companion was contaminated; revert. |
| **P3** | **`TOTALGAP` MOVES** — first step since STEP C to exercise G19. Trap 25's grep: `AU_HH_TARGET` is read by the live PAC host's EC term, a deeply live reader. Direction **NOT** predicted. | — (a worse score is CONTENT, not a stop) |
| **P4** | ⭐ **COVERAGE DOES NOT RISE.** `c_hat` stays **`PARTIAL`**: its `a_c_yh*a_c_pv*(pv_yh(-1) − yh_ratio_hat(-1))` leg is the twin's 7-state pv **collapse**, not production's `pv_yh`, and `pv_yh` is STAGE 8a (`b_*`-blocked). This predicts **against** the obvious expectation. | — |
| **P5** | The four coefficients sum to **1.0** to machine precision and the four `AU_YH_INC_AGG` terms aggregate to **−1.0**. | **K5**: sum ≠ 1 within 1e-12 ⇒ I have read the wrong parameters. |

⛔ **K3 (stop-list 1):** a gate WALL breaks — `pilot_gate` loses a wall, SANE magnitude
(`|yhat_au|<2 %`, `|s_gap|<5 %`), nominal bounds (`pi_au<0.15`, `pi_w<0.50`), an FX sign/phase
leg, BK/PF fails to solve. Repair within the stage or revert.
⛔ **K4 (G7):** no ratchet re-pinned in either direction. `TOTALGAP`/`INSIDE` movement is
**DISCLOSED**, per G19's standing default.

---

## §6 CONTROLS — each must FAIL, and each fails STRUCTURALLY (trap 26)

**C1 — THE ADDING-UP CONTROL.** `consumption.m` asserts
`|beta_cl + beta_ct + beta_cp + au_c_w − 1| < 1e-12`.
⭐ *Negative control:* perturbing any one coefficient by `1e-6` must abort the block. It fails on
a **restriction of production's calibration**, not on a threshold — the class trap 26 demands
after STEP F's C3 tripped on rounding.

**C2 — THE WIRING CONTROL, and it must fail if inert.** After the block, all six names must
appear in `simulation/estimation/consumption/model.inc` and the four coefficients must be
non-zero. ⭐ *Negative control, VERIFIED PRE-EDIT AT 11:23:* all five cherrypicked
`consumption/*.inc` return **0 occurrences** of all six names. So a pass is evidence the wiring
landed, not evidence it was already there.

**C3 — THE TILT CONTROL.** Assert the net loadings of §2.1 (`−0.244553`, `+0.143188`,
`−0.017967`, `+0.119332`) to 1e-9 against `w_sav_*` read from `model_object.json`. Fails
structurally if any share or propensity is misread.

---

## §7 RUN PLAN — rules 1–17

1. Snapshot `parity/equivalence_legs.csv` — **DONE, 11:23**, to the scratchpad. (rule 2)
2. `zsh dd_twin/run_block_check.sh consumption S7G1` — the P1/K1 test. ⭑ For **this** block a
   block check is genuinely cold w.r.t. the six states (§2.4), which is *not* true in general
   (rule 17).
3. Guards off the critical path while MATLAB runs (rule 6).
4. `zsh dd_twin/run_step.sh S7G2` — the full battery. Poll for `dd_twin/S7G2.done`, and accept it
   only if **newer than `S7G2_pilot.log`** (rule 3) and the after-image's mtime beats the run's
   start (rule 2 / trap 30).
5. `diff_legs.py` on the snapshot — **leg verdicts, never totals** (rule 3 of the tool list).
6. ⭐ **THE COLD-START TEST — run it whether or not P1 holds.** `rm dd_twin/data/dbase_updated.mat`,
   full battery again as `S7G3`; it must reproduce `S7G2` with the same `mod_sha1`, the same
   dims and 136 identical legs. That is §3.2's acceptance test for (C), and it is equally the
   acceptance test for "no second pass was needed".
7. Token block diffed against the previous `.done` (rule 7). Report sections inserted **above**
   each block's final token (rule 16).
8. Production untouched; re-run nothing in `dynare/`.

---

# ADDENDUM — S7G2 RESULT, AND THE REPAIR IT FORCED (written after the battery, before the repair edit)

## A1 WHAT S7G2 MEASURED

| | S7H5 (before) | **S7G2** | verdict |
|---|---|---|---|
| P1 cycle / G22 | — | **block compiled, minted, cherrypicked with NO dbase history** | ✅ **HOLDS — no second `consumption` pass is needed** |
| P2 Check B | 100.0 / 99.9 / 33-33 / 0 | **100.0 / 99.9 / 33-33 / 0** | ✅ **HOLDS, bit-unchanged** |
| P5 adding-up | — | sum **1.0**, `1 − sum = 0.0` | ✅ **HOLDS** |
| P3 `TOTALGAP` moves | — | **117 of 136 legs changed, 44 SIGN FLIPS** | ✅ holds — catastrophically |
| dims | 275/100/632 | **275/100/636** (+4 = STEP G's four) | as designed |
| `pilot_gate` | ALL PASS | **ALL PASS** | — |
| `monetary_irf` | TIER 1 **PASS** | ⛔ **TIER 1 STRUCTURAL MISS** | ⛔ **K3 — A WALL BROKE** |
| `shock_battery` / `phase_attribution` | verdicts | ⛔ **ABORTED** (both) | new |

⛔ **THREE TIER-1 WALLS BROKE**: P8 (inflation sign), P12 (employment falls), P17 (unemployment
rises). ⭐ **AND THE SHAPE OF THE FAILURE IS THE DIAGNOSIS**: every peak quarter moved to
**Q192–Q200**, the end of the horizon, with magnitudes 10–50× — inflation `−0.0446 @Q11 →
+0.0769 @Q59`, unemployment `+0.169 @Q8 → −0.224 @Q57`. That is not a wrong coefficient; it is a
**slow, weakly-damped low-frequency mode** that STEP G switched on.

## A2 ⛔⛔⛔ THE CAUSE — A REFUTED INFERENCE AT `fiscal.mod:382`, AND EIGHT 100× FACTORS

STEP F's units disclosure argues, tagged `[stated]`:

> *"production `yhat_dom` (:3110) is `w_c*(dln_c−g_c)+…` and the twin's `AU_YHAT_DOM` is
> `au_w_c*(diff(log(AU_HH_COR))−au_g_c/100)+…` — SAME coefficient, regressor /100.
> **So production's `ln_*_level` is 100*log and its `dln_*` are %/q.**"*

⛔ **The measurement is right and the inference is backwards.** Production settles it in its own
declaration comment, `au_pac.mod:71`:

> `dln_c   // Consumption growth: de-drifted Delta ln_c_level plus the %/q drift g_y; live uses take (dln_c - g_c) into yhat_dom, import IAD, ln_Q_E.`

and in the definition, `au_pac.mod:2353`:
`dln_c = (ln_c_level − ln_c_level(-1)) + g_y + …`, with `g_c = g_y = 0.75`. ⇒
**`(dln_c − g_c) = Δln_c_level`, and the `g` cancels exactly.** Production needs no bridge because
the drift it adds is the drift it subtracts. The twin needs `/100` because it substitutes
`diff(log(X))` for `dln_c` and must scale the **constant** `au_g_c = 0.75` down to meet it. ⭐ **The
`/100` is a fact about the TWIN's `g` CONSTANT, not about production's `ln_*_level`.**

**Four independent confirmations that production's `ln_*_level` is FRACTION:**
1. `au_pac.mod:71` — production's own words, above.
2. `ln_c_level`'s host adds `b3_c*yhat_au` and `ln_ih_level`'s adds `b3_ih*(yhat_au − yhat_au(-1))`; `yhat_au` is FRACTION.
3. `c_hat`'s income base is `(ln_QN_cyc − ln_QN_g − …)/norm_c_inc` at `a_c_y = 1` — a log level over 0.801. `ln_c_level` error-corrects to it.
4. **Weights.** `wealth_gap` loads `kappa_ph = 1` on `ph_gap` (production calls `dln_ph` "fraction-class" in its own comment) against `kappa_ihq = 0.1` on `ln_ih_level`; at 100*log the quantity leg would outweigh the price leg 10:1 inside a composite wealth gap whose price leg carries the unit weight. Likewise `s_H_gap` loads `c_share_sav = 0.826` on `ln_c_level` beside `w_sav_L = 0.896` on the FRACTION `wt_H_real_gap`.

⇒ **EIGHT spurious `100*` factors in `fiscal.mod`**, all from this one inference:

| # | line | equation | live? |
|---|---|---|---|
| 1 | 717 | `AU_S_H_GAP` … `− au_c_share_sav*100*(log(AU_HH_COR) − AU_HH_OCOR_L)` | ⭐ **LIVE via STEP G** |
| 2 | ~760 | `AU_WEALTH_GAP` … `+ au_kappa_ihq*100*(log(AU_IH(-1)) − AU_IH_O(-1))` | ⭐ **LIVE via STEP G** |
| 3–4 | 456–457 | `AU_B_G` … `100*(diff(log(AU_G)) − au_g_g/100)`, same for `AU_IG` | sink |
| 5–6 | 469–470 | `AU_B_H` … `100*(diff(log(AU_HH_COR)) − au_g_c/100)`, `100*(diff(log(AU_IH)) − …)` | sink |
| 7 | 475 | `AU_B_F` … `100*(diff(log(AU_IB)) − au_g_ib/100)` | sink |
| 8 | 656 | `AU_MAPU_HAT` … `100*(diff(log(AU_IH)) − au_g_ih/100)` | sink |

⛔ **THE `AU_PCOM_L` ×100 BRIDGES ARE NOT IN THIS SET AND MUST NOT BE TOUCHED.** `pcom_level` IS
percent — production divides it by 100 itself at `:3385` — so `AU_REV_RES_GAP` and
`AU_PROP_H_REAL_GAP` are correct. Two different bridges, one wrong, one right.

## A3 ⭐ THE LOOP GAIN, COMPUTED — AND IT MATCHES THE SYMPTOM

With `c̃ = log(AU_HH_COR) − AU_HH_OCOR_L`, at the **wrong** scale:
`S_H_gap ⊃ −82.6·c̃` → `fwstock_gap` LR `= (s_fw/theta_fw)·(−82.6 c̃) = −103.2 c̃` →
`wealth_gap` LR `= kappa_fw·(−103.2 c̃) = −51.6 c̃` → target `⊃ a_c_w·(−51.6 c̃) = −6.16 c̃`.
The host's EC term therefore reads `b0_c*(−(1 + 6.16)·c̃)`, i.e. an **effective EC speed
`0.2006 × 7.16 = 1.436` per quarter**, inside a loop carrying an AR(0.9) and a 0.95 accumulator —
a slow, weakly-damped oscillation. **At the correct scale the loop contributes `−0.0616·c̃` and the
effective speed is `0.213`, a 6 % strengthening.** ⇒ the 100× is worth a factor of **100 in the loop
gain**, and it is the whole failure.

## A4 ⚖ G21 IS REFUTED BY THE SAME MEASUREMENT

STEP F raised **G21**: *"`b_H` (`:3251`) subtracts a PERCENT from a FRACTION inside one bracket:
`w_c*(yhat_au − (dln_c − g_c))`"*. `(dln_c − g_c) = Δln_c_level` is **FRACTION**. ⇒ **there is no
seam in production's `b_H`.** The seam is the TWIN's `AU_B_H`, introduced by the same inference, and
it is item 5 above. **G21 is WITHDRAWN, not deferred to M8.**

## A5 THE REPAIR — TWO STEPS, DELIBERATELY, SO THE EXPERIMENT STAYS SINGLE-VARIABLE

**S7G3 — the two LIVE factors (1, 2).**
- **R1**: `monetary_irf` returns to `TIER 1 STRUCTURAL PASS`. **KILL: it does not** ⇒ the diagnosis is wrong; revert STEP G and hand the whole finding to the principal.
- **R2**: peak quarters return from Q19x to single/low-double digits across the battery.
- **R3**: legs land NEAR the S7H5 values but **not identical** — STEP G's four tilts are a real live change and must still move things. ⭐ **If the legs come back BIT-IDENTICAL to S7H5, STEP G is inert and P3 was an artefact of the defect alone.**
- **R4**: Check B unchanged.

**S7G4 — the six SINK factors (3–8).**
- **R5**: **0 of 136 legs move.** ⭐ This is a direct test of STEP E's own claim that the sector accounts are a **dynamic sink**; the claim was measured once, and this measures it again on a changed coefficient rather than a new equation. **KILL: any leg moves** ⇒ the sink claim is false and STEP E's `TOTALGAP` result needs re-reading.

**CONTROL E1 (structural, must fail):** `fiscal.m` asserts that no surviving `100*` multiplies a
`diff(log(...))` or a `(log(...) − ..._O)` object — a grep-assertion over its own `.mod`, so the
defect cannot be reintroduced silently. Negative control: it must fire on the file as it stands
today (8 hits).

---

## A6 ⛔⛔⛔ AMENDMENT TO §A5, WRITTEN WHILE S7G3 WAS RUNNING AND BEFORE ITS RESULT — **MY OWN "SIX SINKS" CLAIM IS FALSE**

§A5 splits the eight factors into "two LIVE" and "six SINK" and puts R1's kill on the two. **The
split is wrong, and I found it by counting readers in the joint model instead of trusting the
STEP E sink claim I had just quoted.** Measured in `consumption_joint.mod`:

| state | readers | live? |
|---|---|---|
| `AU_B_G` | **4** — `AU_TAU_G_GAP`(:2000), `AU_W_G_GAP`(:2018), `AU_B_ROW`, `AU_CP_GAP`(:2048) | ⭐ **LIVE** |
| `AU_B_H` | 2 — `AU_W_H_GAP`, `AU_B_ROW` | near-sink |
| `AU_B_F` | 2 — `AU_W_F_GAP`, `AU_B_ROW` | near-sink |
| `AU_MAPU_HAT` | **0** | sink |

⭐ **AND `AU_B_G` IS LIVE *BECAUSE OF STEP G*.** The chain is
`AU_B_G → AU_TAU_G_GAP → AU_TR_H_REAL_GAP → beta_ct in the live c_hat` — and the middle link is
exactly the row STEP E called *"THE ROW THAT CONSUMES STEP E … §3.2 plus a `c_hat` re-mint is what
turns it on"*. It turned on. Magnitude, at the LR gains of the compiled twin
(`rho_stab_2 = 0.1`, and `AU_TAU_G_GAP`'s AR coefficient is `1 − rho_stab_1 = 0.9` at the compiled
`rho_stab_1 = 0.1` — ⛔ **Check G caught this line naming that 0.9 as `rho_stab_1` itself**; the
LR gain `0.1/(1 − 0.9) = 1` and the −0.176 below are unaffected, only the label was wrong;
`alpha_tr_tauG = 0.4`, `rho_tr = 0.5`, `tau_G_ss = 0.065`;
net `beta_ct` tilt `+0.1432`): a **1 % government-consumption growth deviation** shifts the
consumption target by **−0.176 in log units at the wrong scale**, against **−0.00176** at the right
one.

⇒ **R1's KILL CLAUSE AS WRITTEN IS MIS-SPECIFIED.** S7G3 repairs two of *three* live 100×'s, so
`monetary_irf` returning to TIER 1 PASS is **sufficient but not necessary** evidence for the
diagnosis. **Amended:**

- **R1′** — S7G3's legs move **substantially back toward S7H5** and the Q19x peaks recede. It is
  **not** a kill if TIER 1 stays MISS, because `AU_B_G`'s live 100× survives S7G3 by construction.
- **R1″ — THE REAL KILL MOVES TO S7G4** (all eight fixed): if `monetary_irf` does **not** return to
  `TIER 1 STRUCTURAL PASS` there, the unit diagnosis is wrong; **revert STEP G** and hand the whole
  finding to the principal.
- **R5 is WITHDRAWN.** It predicted "0 of 136 legs move" for the six. `AU_B_G` alone refutes it.
  ⭐ The lesson is trap 25's, one turn further on: *the reader graph must be re-measured after
  every step that adds a reader — STEP G is precisely such a step, and it turned a sink live.*

⚠ **This is a correction to my own pre-registration, made before the measurement it governs.**
Recorded here rather than silently repaired, per §9.

---

## A7 ⛔⛔ S7G3 AND S7G4 — TWO MEASUREMENTS AND ONE SELF-INFLICTED BATTERY

**S7G3 (the two LIVE factors).** Token block **identical to S7G2 except `mod_sha1`**
(`e55f2aae9be5 → bba16a4d2425`): `monetary_irf` still `TIER 1 STRUCTURAL MISS`, `shock_battery`
and `phase_attribution` still `ABORTED`, consumption peak `−0.912 @Q21 → −1.289 @Q48`. ⭐ **R1′
predicted exactly this and R1 as originally written would have mis-fired as a kill** — the amended
clause is why the diagnosis survived its own test rather than being discarded on a mis-specified
one. `AU_B_G`'s live 100× dominates the pair that was fixed.

**S7G4 (the six remaining factors) — VOID, AND THE REASON IS A GUARD EVENT WORTH MORE THAN THE RUN.**
⛔ `PILOT GATE: FAIL`, `WALL 1 replication worst = 6.742e-04 on AU_U_GAP (wall 1e-6)`. Cause: I
removed the six factors from **`fiscal.mod`** and left them in **`fiscal.m`**'s MATLAB replication
(`:132–133`, `:148–150`, `:328`). ⭐ **The `.mod` and that replication are two encodings of one
equation set**, and WALL 1 exists precisely to compare them — it did its job, at the cost of a full
battery. ⚠ I had already synced the replication for the two STEP G3 factors and did not generalise
the habit to the six.

⇒ **CONTROL E1 EXTENDED TO E1b**: the assertion now greps **both** `fiscal.mod` and `fiscal.m` for
a surviving `100*` on a log-level or log-difference object, so the divergence fails **inside the
block**, in one minute, instead of inside WALL 1 twenty minutes later. Both halves fail
structurally on the presence of a token. The `AU_PCOM_L` bridges are exempt by pattern and stay.

⚠ **S7G4's numbers are VOID** — the model it ran was internally inconsistent. The clean measurement
is **S7G5**, and R1″'s kill rides on it.
