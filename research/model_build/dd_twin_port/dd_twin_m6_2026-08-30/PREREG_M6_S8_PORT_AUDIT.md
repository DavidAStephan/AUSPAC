# PRE-REGISTRATION — M6 STAGE 8 STEP 1: **AUDIT THE 28 UNARGUED `PORT` CLAIMS**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1 81c2819b66fc | repo-head 24d00c63, tree CLEAN | flags REGIME=0 COMFX=0 OPS=0 | written 2026-08-30 -->

Driver: `research/sessions_archive/NEW_SESSION_PROMPT.md` §3.1. Trap 42's class: **a bare one-line pin note is a
hypothesis, not an adjudication.** `ln_lambdaN | AU_PROD_TR | PORT` was false on every clause of the
pin's own definition; 28 further `PORT` rows carry a note under 80 characters.

## §0 SCOPE — **PIN-ONLY. NO `.mod`, NO `.m`, NO BATTERY.**

Per driver §5 rule 10 (*"a stage with no model change needs no battery — say so rather than running
one for form"*). The only file edited is `dd_twin/aux/coverage_map_pin.txt` (+ the regenerated
`coverage_inventory.csv` if Check C's S1 freshness leg requires it). `mod_sha1` MUST NOT move.

## §1 METHOD — the three questions, answered from the EQUATIONS

For each of the 28 rows, from `dynare/au_pac.mod` and `dd_twin/model/consumption_joint.mod`:

1. Does the twin carry **the same object**, or a differently-constructed one?
2. Does the twin carry **production's coefficients**? ⭐ **Name-absence is NOT disproof** — the twin
   systematically *renames* (`lambda_i` -> `au_taylor_rho`) and *pre-multiplies*
   (`au_taylor_pi_r = (1-lambda_i)*alpha_i_live`). So the test is run on **VALUES**, matching every
   production parameter in the equation against all 650 twin parameter values.
3. Are the two read **in the same place for the same purpose**? — answered from the **reader graph
   on both sides**, not from the note.

## §2 PREDICTIONS

| # | prediction | kill clause |
|---|---|---|
| **P1** | **COVERAGE falls 112 -> 104.** Eight of the 28 fail. Twenty stand. | If fewer than 3 or more than 12 fail, my reading of the pin's own `PORT` definition is wrong — stop and re-derive it before editing. |
| **P2** | The downgrades split **SUBST +5, PARTIAL +2, DDFORM +1**, and one row (`ln_QN_nm_cyc`) is a **MIS-MAP to the wrong production equation** and is removed outright. | — |
| **P3** | `UNADJUDICATED` is **UNCHANGED at 159**: `ln_QN_nm_cyc` leaves the pin (+1) and `ln_QN_m_cyc` enters it (-1). | If it moves, my row bookkeeping is wrong. |
| **P4** | SUBST **24 -> 29**, PARTIAL **57 -> 59**, DDFORM **13 -> 14**, pin rows **219 -> 219**. | — |
| **P5** | Check C stays **PASS** — S3's ratchets are `COVERAGE >= 26` (104 passes) and `UNADJUDICATED <= 324` (159 passes). ⛔ **The ratchet is NOT re-pinned in either direction** (G7). | If S3 fails, stop. |
| **P6** | **No other guard moves at all.** No `.mod`/`.m` edit ⇒ `mod_sha1` stays `81c2819b66fc` ⇒ B/F/V/D/S/T/L/R/Y unchanged PASS, X unchanged 2 OPEN, Z(36)/U/W unchanged FAIL. | Any movement in B or F means I touched a model file. |

⭐ **NOT PREDICTED** (stated as unknown, per §9): whether `check_coverage.py`'s S1 freshness leg
requires `coverage_inventory.csv` to be regenerated after a pin edit. I will run it and find out.

## §3 THE CONTROL — **RUN BEFORE BEING WRITTEN DOWN (rule 26), AND STRUCTURAL (trap 40)**

**NC-A: no single twin equation may carry both a `PORT` and a `SUBST` verdict.** A `PORT` says the
twin reproduces production's equation; a `SUBST` says the same twin equation is a *different object*
from production's. Both cannot be true of one twin equation.

⭐ It is **structural, not numerical** — it reads the pin's own relation column, and a violation is a
self-contradiction rather than a threshold breach.

⛔ **Deliberately NARROWED, and here is why the broad form is wrong.** Run broad (`PORT` + any
non-`PORT`) it fires on **13** twin equations, and 11 of those are *legitimate*:
- **`PORT`+`DDFORM`** is the pin's **documented fusion pattern** — production splits a growth law and
  a level accumulation across two equations and the twin fuses them into one, so the growth half is
  `PORT` and the accumulation half `DDFORM` **against the same twin equation** (see the pin's own
  `ln_Q_nm_dem | AU_Q_NM_DEM_L | DDFORM` note).
- **`PORT`+`MINT`** is the **belief namespace**, a different model that the joint model never sees.

**MEASURED BEFORE WRITING THIS SECTION:** narrowed to `PORT`+`SUBST` it fires on **exactly 2** twin
equations — `AU_ELS_L` (L127 `ln_Leff_cyc`=PORT vs L264 `ln_N_eff`=SUBST) and `AU_RW_L`
(L106 `ln_rw_level`=PORT vs L329 `rw_gap`=SUBST) — **and on nothing else**.

⭐⭐ **The control rediscovered 2 of the 8 downgrades on its own, from the pin's structure alone,
with no input from my reading of the equations.** That is the independent corroboration §9 asks for.

**PASS condition after the edit: NC-A fires 0 times.** If it still fires, the edit is incomplete.

## §4 THE EIGHT DOWNGRADES — stated in advance, with the evidence each rests on

| row | -> | the decisive evidence |
|---|---|---|
| `ln_QN_nm_cyc \| AU_QNM_CYC` | **REMOVED (mis-map)** | `AU_QNM_CYC` carries `au_kappa_qk_m`/`au_w_ttb4..16`, which are production's **`ln_QN_m`** (MINING) parameters; `ln_QN_nm_cyc` (:2486) contains **none** of them. **Every one of its 5 twin readers matches a production reader of `ln_QN_m_cyc`, and none matches a reader of `ln_QN_nm_cyc`.** It is scaled by the **mining** share (`phi_fo*w_qn_m`). ⭐ **The pin already says so at L232** — *"AU_YSTAR_L / AU_QNM_CYC stand in for ln_QN_cyc / ln_QN_m_cyc"*. |
| `ln_QN_m_cyc \| AU_QNM_CYC` | **ADDED as PARTIAL** | The `kappa_qk_m = 0.51` capital leg is reproduced with all 14 parameters exact; the `(1 - kappa_qk_m) = 0.49` effective-labour and potential-trend legs are absent. |
| `ln_rw_level \| AU_RW_L` | **SUBST** | The pin **already carries `rw_gap \| AU_RW_L \| SUBST`** (argued: the twin's deflator is a CPI, production's is the VA deflator). `ln_rw_level` is `rw_gap` **accumulated onto the same twin equation**. The pin's own doctrine: *"a level accumulated from a substituted growth rate is substituted too."* |
| `ln_Leff_cyc \| AU_ELS_L` | **SUBST** | The pin **already carries `ln_N_eff \| AU_ELS_L \| SUBST`**, under a comment block that rules on `AU_ELS_L` *by name*. `ln_Leff_cyc` differs from `ln_N_eff` by carrying **`dln_lambdaN`** — pinned SUBST at L131 — so it is strictly **further** from the twin's object than the row already ruled SUBST. |
| `ln_QN_g_target \| AU_QN_G_TARGET` | **SUBST** | Accumulates **`dln_y_star`**, pinned `SUBST` at L128 (five-way VA potential vs the twin's two-way). Identical shape to `ln_QN_cyc`, which STEP L3 ruled SUBST on exactly this inheritance. |
| `rKB_hat \| AU_RKB_GAP` | **SUBST** | Production is `rho_rKB_aux(0.162)*lag + a_rKB_uc(33.87)*(uc_k_gap(-1)/100)`; the twin is `au_rkb_i10y*AU_I10Y_GAP + au_rkb_ar_L1(0.2328)*lag - au_rkb_fisher*(AU_PIBAR - au_pi_ss)`. **Different driver, different AR, and NEITHER production parameter exists in the twin at ANY name or value.** |
| `ln_K \| AU_K` | **SUBST** | Production's `ln_K` accumulates **`dln_k`, declared at :81 as BUSINESS-capital growth**, is **reporting-only with ZERO readers**; the twin's `AU_K = AU_KB + AU_KH` **includes dwellings at `delta_h`** and **feeds the CES**. Production's CES reads `ln_K_nm`, whose twin counterpart is `AU_KB_NM`. |
| `pi_w \| AU_W` | **PARTIAL** | Five legs exact (`lambda_w`, both `0.5021` complements, `lambda_rw`, `lambda_rw_lvl`) and `gamma_w = 0` is a structural zero — but the **`kappa_spill*share_n_m` mining-wage spillover is ABSENT with LIVE non-zero coefficients** (0.3908 x 0.02; `kappa_spill` and `share_n_m` occur **0** times in the twin while `AU_DLN_KM` and `AU_IB_M` both exist), and `kappa_w*pv_u_gap` is replaced by a one-lag `au_w_slack*AU_U_GAP(-1)`. The note itself said *"speeds-only"* — which is the pin's definition of **PARTIAL**, not `PORT`. |
| `ln_ib_level \| AU_IB` | **DDFORM** | Production is `w_ib_nm(0.79)*ln_ib_level_nm + w_ib_m(0.21)*ln_ib_m_cyc`, a share-weighted **log** composite; the twin is `AU_IB = AU_IB_M + AU_IB_NM`, an exact **levels** sum carrying **neither** weight. The QUANTITY is reproduced, the EQUATION is not — the pin's own `DDFORM` definition, and `AU_IB` already carries two DDFORM rows. |

## §5 THE TWENTY THAT STAND — spot-verified arithmetic, not asserted

`i_gap` `yh_ratio_hat` `tau_PAYG_gap` `dln_ib_m` `ib_m_hat` `pcom_bar` `ln_ib_level_nm` `hd_gap`
`ln_n_level_nm` `dln_g` `yhat_us` `dln_k_dw` `dln_k_dw_use` `yhat_ag_gap` `dln_x_ag_use`
`yhat_nmk_gap` `dln_k_g` `ln_K_g` `nmk_trend` `iv_gap`

Three pre-multiplied coefficients verified to the last digit, which is what makes "the twin does not
contain production's parameter name" a **non-**disproof:
- `au_taylor_pi_r  = 0.01272424        = (1 - lambda_i)*alpha_i_live`
- `au_n_ygap_sr    = -0.03962264150943396 = b5_n / w_qn_nm`
- `au_binv_ygap    = 1.183533447684391 = b3_ib / w_qn_nm`

## §6 WHAT THIS STEP DOES **NOT** DO

⛔ No model change, so no battery (rule 10). ⛔ No ratchet re-pinned (G7). ⛔ Production READ-ONLY.
⛔ **No row is re-classified on an inference** (trap 32) — every downgrade above rests either on a
parameter VALUE, on the reader graph, or on a verdict the pin itself already argues elsewhere.
