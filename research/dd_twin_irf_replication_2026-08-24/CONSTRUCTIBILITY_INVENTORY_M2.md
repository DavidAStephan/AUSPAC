# CONSTRUCTIBILITY INVENTORY — M2, the belief layer (driver `NEXT_SESSION_dd_twin_M2_BELIEF.md` §3.2 / STEP 1)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 6bedf259de8e10aab131498e7b8f3a2168f56c52 (VERIFIED at read time) | repo-head: 70cbc41a | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-25 -->

**Rule P47 pattern. This is a READING of the compiled model, not a design.** Every row carries
`file:line` on both sides. No model file changed; no parameter moved.

---

## §0 THE HEADLINE — the driver's §3.2 question, answered, and it re-orders M2

> §3.2 asked: *"`yhat_nmk_gap` and `yhat_dw_gap` are non-market-services and dwellings VA gaps —
> the very industry objects `PD-1` was withdrawn over. If the belief VAR cannot be ported without
> them, M3 comes first. Answer that by READING, and record the answer either way."*

⭑⭑⭑ **THE ANSWER IS THAT THE QUESTION SPLITS IN TWO, AND THE TWO HALVES HAVE OPPOSITE ANSWERS.**

| half | what it is | verdict |
|---|---|---|
| **M2-MINT** | producing production's frozen `h_pac_*` vectors from production's companion | ✅ **UNBLOCKED TODAY.** Needs **no** live twin object at all. |
| **M2-APPLY** | multiplying that vector by the **live realized states** it reads | ⛔ **BLOCKED on M3, M4 and M5.** |

**⇒ So M3 does come first — and so do M4 and M5.** The belief layer's *application* is the LAST
thing that can be completed, not the first. ⛔ **This contradicts the workflow §5 rationale for
scheduling M2 early** (*"every re-mint changes every IRF at once … do it while there is least to
invalidate"*). §4 below is the recommended re-scope. **The ruling is the principal's.**

---

## §1 ⛔⛔ THREE STRUCTURAL CORRECTIONS TO THE DRIVER, ALL `[stated]`

**(1) THE `b_*` BLOCK IS NOT THE MINTING COMPANION, AND IT NEVER WAS.**
The driver's §3.2 says *"Production's belief VAR is 17 `b_*` state copies over gap-space objects the
twin does not construct"*, and §3.3 says to *"port production's belief VAR (the `b_*` block) and
re-mint every companion from it."* **The `b_*` block cannot mint anything.** Its only consumers are
the five forward-PV objects — `pv_u_gap` (`au_pac.mod:2691`), `pv_yh` (`:2753`), `pv_r_lh_gap`
(`:2761`), `pv_i` (`:2825`), `pv_i_uip` (`:2864`). **No `pac_expectation_*` equation reads any `b_*`
state.** Verified by reference sweep over all twelve.

**(2) IT IS 12 EQUATIONS, NOT 17.** `au_pac.mod:2074–2108`. Of the 17 `b_*` **endogenous**,
**five are not belief states at all** — `b_F`/`b_G`/`b_H`/`b_N`/`b_ROW` (`:3244–3280`) are the
**sectoral net-lending flows** (firms / government / households / foreign), a `b_` prefix collision.
⚠ **A port worked off "17 `b_*` states" would drag the financial-accounts block into M2.**

**(3) THE MINTING COMPANIONS ARE THE SIX STANDALONE `dynare/aux/aux_*.mod` VARs — AND THE TWIN
ALREADY READS THEM.** `dd_twin/run_design2_mint.m:41` and `dd_twin/run_pilot.m:115` call
`make_design2(S(i), <repo>/dynare/aux, blocks/)`. ⭑ **So "with no hand-feeding" (§3.3) misdescribes
the state of play: nothing is hand-fed.** `dd_twin/blocks/consumption_design2.mod` is a permanent
generated artefact built from `dynare/aux/aux_consumption.mod`.

⭑ **What is actually different is the SHIPPED block, and it is a one-line diff:**

```
SHIPPED  dd_twin/blocks/consumption.mod:177
  var_model(model_name = esat_consumption, structural, eqtags =
    ['AU_HH_OCOR_L','AU_I_GAP','AU_I_GAP_LAG','AU_PI_GAP','AU_YH_RATIO','AU_Y_GAP','AU_U_GAP','AU_TAU_PAYG_GAP']);   //  8 states

PROOF    dd_twin/blocks/consumption_design2.mod:170   // production's 23-state gap-space companion
```

⛔⛔⭑⭑⭑ **A CORRECTION I PUBLISHED IN THIS DOCUMENT AND THEN REFUTED — RECORDED IN FULL, because
the sequence is the lesson.** Mid-session I wrote that *"M2 is one line"* was wrong, on the ground
that the twin's compiled `AU_I_GAP` law carries production's **LIVE** `lambda_i = 0.9576` rather
than its **BELIEF** `a1_i = 0.93`, and concluded *"the twin has collapsed production's insulation."*
⛔ **That conclusion is WRONG and is withdrawn.** I compared the **joint** model's law against
production's **companion** law. They are supposed to differ.

⭑ **What the block actually does, `[stated]`:**
`dd_twin/blocks/consumption.mod:232` writes the companion's rate law as
`AU_I_GAP = a1_i*AU_I_GAP(-1) + a2_i*AU_I_GAP_LAG(-1) + alpha_i_belief*AU_PI_GAP(-1) - beta_u_belief*AU_U_GAP`,
under the heading *"PORTED perceived laws: production's belief VAR, state-mapped"* and citing
`au_pac.mod:2097`. `dd_twin/blocks/consumption.m:48-67` sets every one of those from the **compiled
production model** — `pprod('a1_i')`, `pprod('alpha_i_belief')`, `pprod('beta_u_belief')`,
`pprod('lambda_q')`, `pprod('sigma_q')`, `pprod('okun_coeff')`, … (the `.mod` literals `0.03`/`0.05`
are placeholders the builder overwrites). And `consumption.mod:270` states the mechanism outright:
the live law is *"written on a dummy and renamed at cherrypick (the Zimic idiom), so the JOINT model
runs the live law while the companion mint sees the belief AR above."*

⇒ ⭑⭑⭑ **THE TWIN ALREADY IMPLEMENTS PRODUCTION'S CONSTRUCTION — mint from BELIEF, apply to
REALIZED — and the driver's §3.1 ("a WIRING change, not a research problem") is RIGHT.** My
intermediate rejection of it is struck.

⚠⚠⚠ **THE LESSON, and it is §2(B) of the driver turned on its own reader:** *a twin object is not
production's object* cuts **both ways**. I checked the twin against production and found a
difference — but I had picked the wrong **twin** artefact (joint, not block) and the wrong
**production** artefact (companion, not live). **Two objects that are supposed to differ, compared,
will always yield a finding.** ⭑ **Name which of the four artefacts you are on — twin block / twin
joint / production live / production companion — BEFORE reading a difference as a defect.**

## §1.1 ⭑⭑⭑ SO WHAT IS THE ACTUAL GAP? THE BLOCK'S OWN COMMENTS NAME IT

The companion spans **8 states against production's 23**, and `consumption.mod` discloses each
omission where it makes it:
- `:243` — the three price-pass-through legs of `b_pi_au_gap` (`au_pac.mod:2103`:
  `alpha_pc_belief`, `beta_pc_m_belief`, `gamma_oil_belief`) *"read `piQ`/`pi_m`/`pcom` states this
  companion does not carry — **DROPPED, disclosed**"*, at a stated weight share **< 0.01 %**
- `:256` — *"the `delta*b_yhat_us` and `phi_g_belief*b_g_gap` legs are **DROPPED, disclosed**
  (production h shares 0.6 % / 0.4 %)"*
- `:239` — the four-sector VA-weighted gap combo is mapped onto the aggregate: *"exact in the
  aggregate, **industry distribution lost** (disclosed)"*

⭑ **M2's content is therefore exactly: restore the dropped legs and the missing states.** The
coefficients on the 8 states already present are production's belief values.

## §2 THE MEASURED GAP — the twin carries 22 of production's 130 h-vector terms (17 %)

Production's frozen literals vs the twin's shipped vectors, both parsed from the `.mod`s:

| PAC block | production states | twin states | twin shipped vector |
|---|---|---|---|
| `pac_c` / consumption | **23** | **8** | `h_pac_consumption_component1..4` |
| `pac_ib_nm` / binv | **22** | **2** | `h_pac_binv_component1..2` |
| `pac_pQ_nm` / pq | **22** | **6** | `h_pac_pq_component*` |
| `pac_n_nm` / n | **21** | **2** | `h_pac_n_component*` |
| `pac_ih` / ih | **20** | **3** | `h_pac_ih_component*` |
| `pac_ib_m` / mining | **22** | **1** | `h_pac_mining_var_AU_IB_M_O_lag_1` (that one state only) |
| **total distinct terms** | **130** | **22** | **17 %** |

⭑ **This is the honest size of M2**, and it is consistent with Check V's **MINTED 137 / 300 live
parameters** (re-run this session: `CHECK V: PASS`, `ESTIMATED 20 IMPOSED 30 PORTED 74 DERIVED 25
MINTED 137 UNTAGGED 14`).

---

## §3 THE INVENTORY — 35 distinct states, adjudicated one at a time

`PRESENT` the twin carries a counterpart · `CONSTRUCTIBLE` writable from objects the twin already
has, **no new data and no unported block** · `BLOCKED-M<n>` needs a block · `DATA` needs a series
that does not exist.

### 3.1 ✅ PRESENT — 16 states

| state | production | twin | note |
|---|---|---|---|
| `dln_pcom` | `:3085` | `AU_DPCOM` `consumption_joint.mod:848` | |
| `pcom_bar` | `:2374` | `AU_PCOM_BAR` `:845` | |
| `yhat_us` | `:2323` | `AU_YHAT_US` `:839` | **same AR(1) form** |
| `q_m_gap` | `:2282` | `AU_QM_GAP` `:1019` | **same form**, incl. the `pcom` gap and `yhat_us` legs |
| `i_gap` | `:2291` | `AU_I_GAP` `:818` | same Taylor form |
| `i_gap_lag` | lag copy | `AU_I_GAP_LAG` | |
| `s_gap` | `:2878` | `AU_S_GAP` `:926` | ⚠ SUBST — twin error-corrects to **zero**, production to `s_bar` (§1.-169). M5. |
| `pi_au_gap` | `:2265` | `AU_PI_GAP` `:827` | ⚠ SUBST — CPI-for-VA-deflator. M4. |
| `pibar_au` | `:2335` | `AU_PIBAR` `:824` | ⚠ same SUBST, inherited |
| `u_gap` | `:2684` | `AU_U_GAP` `:1061` | ⚠ SUBST — estimated Okun vs production's **accounting identity** on `ln_n_level`. M3/M4. |
| `tau_PAYG_gap` | `:3348` | `AU_TAU_PAYG_GAP` `:815` | |
| `yh_ratio_hat` | `:2137` | `AU_YH_RATIO` `:812` | **PORT** (pinned) |
| `rKB_hat` | `:2153` | `AU_RKB_GAP` `:929` | **PORT** (pinned, P67C bridge) |
| `pi_w_gap` | `:2268` | `AU_PIW_GAP` `:998` | |
| `ib_hat` | `:2147` | `AU_IB_NM_TARGET` | PARTIAL (`tau_CIT` owed) |
| `ih_hat` | `:2192` | `AU_IH_TARGET` | PARTIAL (`a_ih_ph`/`a_ih_pnew` — **DATA**, dwelling deflator) |

### 3.2 ⭑ CONSTRUCTIBLE TODAY — 8 states, and this is the surprise

⭑⭑⭑ **Production carries these as small REDUCED-FORM AR LAWS precisely so the belief VAR stays
small.** They are **not** the structural blocks their names suggest, and none needs new data:

| state | production law | why it is constructible now |
|---|---|---|
| `pcom_gap` | `:2378` `pcom_level − pcom_bar` | the twin already writes `AU_PCOM_L−AU_PCOM_BAR` inline at `:1019` |
| `s_gap_lag` | lag copy | one line, mirrors `AU_I_GAP_LAG` |
| `ibar` | `:2329` AR(1) → `i_ss` | **autonomous** — reads nothing |
| `pibar_us` | `:2338` AR(1) → `pi_ss_us` | **autonomous** — reads nothing |
| `pi_us_gap` | `:2326` AR(1) + `kappa_pi_us*yhat_us(-1)` | `AU_YHAT_US` exists |
| `dln_pop_bar` | `:3333` AR(1) + `eps_pop_bar` | `AU_POP_L` is a twin **exogenous** |
| `tau_GST_gap` | `:3345` AR(1) + `alpha_tau*yhat_au(-1)` | **exactly the form the twin already ships** at `AU_TAU_PAYG_GAP:815` |
| `tau_CIT_gap` | `:3371` same form | as above |
| `wt_H_real_gap` | `:3375` AR(1) on `yhat_au`,`u_gap`,`tau_PAYG_gap` | all three present |
| `g_gap` (live `g_dem_gap`) | `:2645` cumulated `(dln_g − g_g)` | `AU_G`/`AU_G_O`/`au_g_g` at `:1034/:1037` |

⛔ **CORRECTION TO MY OWN FIRST READING, recorded rather than quietly dropped:** I initially
classed `pi_us_gap`/`pibar_us`/`ibar` as *"ABSENT — foreign block"* and `tau_GST_gap`/`tau_CIT_gap`/
`wt_H_real_gap` as *"ABSENT — fiscal/household"*, reasoning from their **names**. Reading their
**equations** refuted it: every one is a self-contained AR proxy. ⭑ **The foreign-block and
fiscal DATA blockers in workflow §7 are real, but they do NOT block these belief states.**

### 3.3 ⛔ BLOCKED — 5 states, and they are the ones that decide the ordering

| state | production | what it needs | owner |
|---|---|---|---|
| `yhat_nm` | `:2278` AR on `yhat_dom − w_ib*w_ib_m*dln_ib_m` | `yhat_dom` `:3110` — six expenditure legs the twin **has**, but also `iv_gap` `:3115`, **`iv_ag` `:3117` (needs `yhat_ag_gap` = agriculture)**, `iv_m`, and a `dln_ig` govt-investment split the twin does not carry (one govt aggregate only) | **M3** |
| `yhat_nmk_gap` | `:2285` | `yhat_nm_dem` `:3156` = `ln_Q_nm_dem − w_qn_nm*ln_QN_nm − kappa_mqc*qn_m_abs` — **the non-mining VA decomposition** | **M3** |
| `yhat_dw_gap` | `:2288` | `ph_gap` `:3209` (house prices) **and** `yhat_nm_dem` | **M3** |
| `pi_m` | `:3056` `w_m_ne*pi_m_ne + w_m_e*pi_m_e` | the import-price block | **M4/M5** |
| `piQ` | `:2341` GDP-deflator inflation from `pQ_level` | ⛔ **DATA — the non-mining VA deflator.** Twin's `AU_PQ` is `au_cpi` (`build_dbase.m:57`) | **Phase 4** |

⭑ **The driver's §3.2 instinct was right but for the wrong reason.** `yhat_nmk_gap` and
`yhat_dw_gap` are **not** themselves the five-way VA gaps — they are compact AR laws sitting beside
`yhat_nm` in the belief-seam block. **They reach M3 through `yhat_nm_dem` and `ph_gap`**, one level
down. The conclusion (M3 first) survives; the stated mechanism does not.

### 3.4 The six block targets

`c_hat` `:2140` → `AU_HH_TARGET` PARTIAL (M5) · `ib_hat` `:2147` PARTIAL · `ib_m_hat` `:2389`
PARTIAL · `ih_hat` `:2192` PARTIAL (DATA) · `n_hat` `:2199` → `AU_N_TARGET` **SUBST** (M3/M4) ·
`piQ_hat` `:2121` → `AU_PQ_TARGET` **SUBST** (M4). All six already pinned in `coverage_map_pin.txt`.

---

## §4 THE RECOMMENDED RE-SCOPE — and why it dissolves the workflow's own objection

Workflow §5 puts M2 early because *"every re-mint changes every IRF at once."* §3 says M2 cannot
**complete** early. ⭑ **Both survive if M2 is split at the seam §0 found:**

- **M2a — GIVE THE TWIN PRODUCTION'S BELIEF WEIGHTS (start now).** ⛔ **NOT by extending the eqtags
  list** (§1's correction: that mints from the twin's realized laws). **The architecture that
  matches production is FROZEN LITERALS × LIVE VARIABLES**, which is exactly what `au_pac.mod` does
  and what `design2_mint.m` already produces: the rig compiles production's companion standalone and
  returns numeric h-vectors (`d2.vals_c1/vals_c2`) plus the growth-neutrality scalar `d2.gn1`,
  reconciled against production's frozen literals at **4.716e-17**. M2a wires those minted values
  into the shipped block as fixed parameters multiplying the twin's live counterparts, for the
  **24 of 35** states that have one. Coverage rises monotonically; the six `pac_expectation_*` rows
  move `SUBST → PARTIAL` as terms land, and reach `PORT` only when the last state does.
  ⚠ **Cost, stated: this is six blocks of rewiring, not one line**, and it retires the twin's live
  `var_model`/`pac_model` mint in favour of production's offline-mint architecture.
- **M2b — the remaining 5 states** land **with** the block that constructs them (M3 ×3, M4 ×1,
  Phase 4 ×1). No separate milestone.
- **The `b_*` block + the five `pv_*` objects are a SEPARATE port** — currently unowned by any
  milestone. It belongs with **M5 financial**, not M2.

⚠ **THE HONEST COST, stated before anyone can spin it:** this does **not** avoid re-mints. The
Design II mint is a function of *(production companion) × (the twin's own target/host structure)*,
and M3–M5 will change the targets (`AU_HH_TARGET` gains legs, `AU_N_TARGET` stops being a SUBST).
**Every such change forces a re-mint and invalidates acceptance tests taken before it.** What the
split buys is that the **companion side stops moving now**, which is the larger of the two sources
of churn — not that churn ends.

⚖ **PRINCIPAL'S CALL, and the driver's standing authority does not cover it:** re-ordering
milestones **changes what a tier scores on** and re-sequences the programme. §0's authority list
permits (a)–(e); this is none of them. **No model file has been touched.**

## §5 STATED LIMITS
1. **Set membership is not specification equivalence** (Check N's stated limit, and it applies
   here). `PRESENT` means a counterpart exists — four of the sixteen are flagged SUBST precisely
   because presence is not fidelity. A companion holding all the right states can still load them
   with the wrong sign.
2. **`CONSTRUCTIBLE` is a claim about inputs, not about coefficients.** Each of the eight still owes
   production's compiled parameter values at `1e-12` in its block report.
3. **The 130-vs-22 count is of h-vector TERMS**, parsed from parameter names on both sides. It is
   not a variance contribution — §1.-172's warning that a loading ratio is not a contribution
   applies.
4. **`iv_m`/`iv_gap` were not traced to their own definitions**; they are recorded as blocking
   `yhat_dom` on the strength of `:3110` reading them. If either turns out constructible, `yhat_nm`
   still blocks on `iv_ag` → `yhat_ag_gap`.
