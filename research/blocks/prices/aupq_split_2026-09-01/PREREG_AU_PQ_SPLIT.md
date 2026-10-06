# PREREG — THE `AU_PQ` SPLIT (stage tag **PQ1**), and its named fallback **PQ1b**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: c4265e99 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->
<!-- twin BEFORE: endo 330 (aux 65) | exo 115 | param 683 | mod_sha1 ef004854ab30 | COVERAGE 133/377 = 35.3 % -->

Authorized by §1.-254(2). Specification: `research/blocks/prices/deflator_2026-09-01/DESIGN_AU_PQ_SPLIT.md`.
**Written BEFORE any edit** (driver §3.5). Every number below is a PREDICTION, not a result.

---

## §0 PREMISES RE-VERIFIED FIRST (driver §1) — ALL TRUE `[stated]`

| premise | driver says | measured |
|---|---|---|
| head | `73a40b69` + one docs commit, tree CLEAN | `c4265e99`, clean ✅ |
| twin | endo 330 (aux 65) / exo 115 / param 683 / `ef004854ab30` | identical ✅ |
| coverage | 133/377 = 35.3 % | identical ✅ |
| guards | 17, sixteen clean; **X** 1 OPEN `S4:beta_ct`; **Z** FAIL 33 by design | identical ✅ |
| battery | `E1A`, 0 ABORTS, PILOT ALL PASS, walls 0.0004/0.0072/0.0066 | identical ✅ |
| PF | `PF PHASE-2 PROBE: PASS` | identical ✅ |

## §0.1 THE DESIGN'S OWN PREMISE, CHECKED RATHER THAN ASSUMED

The design drops `b_ECM_pc` because "the twin has **no** `p_M_ne_level`". **Verified and UPHELD.**
`au_pac.mod:2306` `p_C_star_level = (1-omega_pc)*pQ_level_nm + omega_pc*p_M_ne_level`, and the twin's
`AU_P_M_L` is `coverage_inventory.csv:49` = production's **`p_M_level`** (`:2302`, accumulating the
**composite** `pi_m`), not `p_M_ne_level` (`:3059`, accumulating `pi_m_ne`). Substituting the
composite into a **level anchor** is the mining-`pcom_gap` error class. ⇒ **DROP the leg, row lands
PARTIAL**, exactly as specified. `[stated]`

⭐ **AND A CONSEQUENCE THE DESIGN DID NOT PRICE.** `p_IB_star_level` (`:2313`) and `p_IH_star_level`
(`:2319`) are `omega*pQ_level_nm + (1-omega)*p_M_level` — the **composite**, which the twin HAS.
`coverage_map_pin.txt:556` records `AU_P_M_L` as paying "HALF that debt", the other half being
"pQ_level_nm — the VA deflator the twin's panel has never carried". **This stage builds that half.**
⛔ **NOT IN SCOPE HERE** — recorded as unlocked, not claimed.

---

## §1 WHAT IS BUILT

| # | change | file |
|---|---|---|
| 1 | `AU_PQ_NM` endogenous; the **existing** PAC host re-pointed to it (LHS, EC gap, own lag) | `blocks/prices.mod` |
| 2 | **NEW** `AU_CPI` law for `AU_PQ` = production's `pi_c` (`au_pac.mod:3063`), less the ECM leg | `blocks/prices.mod` |
| 3 | `AU_RW_L`, `AU_W_O` re-pointed to `AU_PQ_NM` | `blocks/wages.mod` |
| 4 | the O-target regressand re-based: `AU_PQ_tmp = log(AU_PQ_NM)`; `au_wage_tar_const` likewise | `prices.m:34`, `wages.m` |
| 5 | h-vector + GN correction **re-minted at the re-pointed host** (`pac.update.expectation`) | existing call |
| 6 | histories | ✅ already landed inert (§1.-251) |

Five parameters PORTED, never typed, via `pprod`: `au_rho_pc` ← `rho_pc` 0.6609 · `au_omega_pc` ←
`omega_pc` 0.2162 · `au_w_c_nm_core` ← `w_c_nm_core` 0.8484 · `au_w_c_nmk_core` ← `w_c_nmk_core`
0.1516 · `au_alpha_gst` ← `alpha_GST` 0.05.

**Disclosed debts (not closed):** `b_ECM_pc` DROPPED ⇒ PARTIAL · `AU_PI_M` is a **frozen varexo**
(Check F), so **21.62 %** of the CPI's core weight cannot move on any shock · production's leg is
`pi_m_ne`, the twin's is the **composite** `AU_PI_M` · the expenditure-vs-VA wedge stays open
(§1.-245(7)).

---

## §2 THE MEASUREMENTS THAT SHAPE THIS PREREG — TAKEN BY ARITHMETIC, NO SOLVE (driver §6)

**M1 — the deflators do not share a drift.** 1993Q1–2025Q4, n=132:
mean CPI inflation **0.6631 %/q** (2.652 %/yr); mean `dfd_ipd` **0.5796 %/q** (2.319 %/yr).
⇒ **wedge +0.0834 %/q = +0.334 pp/yr, cumulating +10.93 pp.** `[stated]`

**M2 — `AU_PI_M`'s mean is `pi_ss_au` BY CONSTRUCTION** (`belief_core_dbase.m:112-125`: AR(1) about
`pcore('pi_ss_au')` with zero-mean FX forcing). With `(1-omega_pc)*(w_c_nm_core+w_c_nmk_core)+omega_pc
= 1` **exactly** (0.8484+0.1516=1.0000), the new law's steady state is `pi_ss_au` = 0.625 %/q.
⇒ **the SS is safe by arithmetic; no battery was spent to learn it.** `[stated]`

**M3 — but the HISTORY does not sit at that SS.** Predicted mean of the new residual:
`0.6631 − [0.6609·0.6631 + 0.3391·(0.7838·(0.8484·0.5796 + 0.1516·0.625) + 0.2162·0.625)]`
= **+0.0232 %/q**, whose long-run CPI-inflation equivalent is `0.0232/(1−0.6609)` = **+0.0684 %/q**.
⚠ Against BGP walls of **0.013 / 0.022 / 0.020 %/q** that is **3–5×** the wall. `[inferred]`
⇒ `res_AU_PQ_C` is **CARRIED** in the projection, on a **named** ground: it carries the §1.-245(7)
**ruled-open** expenditure-vs-VA wedge, which is a structural cap of the twin, not a launch
disequilibrium. **CONTROL A exists to make that claim falsifiable.**

**M4 — ⛔⛔ THE RE-POINTED WAGE ANCHOR TRENDS, AND THIS IS THE STAGE'S REAL RISK.**
`log(W) − log(P) − log(Y/N)`, the `AU_RW_L` proxy, 1993Q1–2025Q4:

| deflator | drift | total swing | sd |
|---|---|---|---|
| `AU_PQ` (au_cpi) — today | +0.0225 %/q = **+0.090 pp/yr** | **+2.94 pp** | 2.37 |
| `AU_PQ_NM` (dfd_ipd) — proposed | +0.1059 %/q = **+0.424 pp/yr** | **+13.87 pp** | 4.22 |

⇒ re-pointing makes the anchor **4.7× more trending and 1.8× more dispersed**, and it is a **LEVEL**
leg (`au_ecm_pac_w*AU_RW_L(-1)`, loading 0.055). ⭐ **This is verbatim the §1.-188 refusal criterion**
("AU_YHAT_NM_DEM TRENDS −10.85 pp across the sample ... and this is a LEVEL leg").
⛔ **IT IS NOT A REASON TO REFUSE IN ADVANCE.** M6 STAGE 1 overturned that refusal on the ground that
**"a history statistic does not bound an IRF"** and landed the leg after measuring it. So this stage
**lands and measures**, with the trend written down first as a named, pre-registered risk.

**M5 — ⭐⭐ THE DESIGN'S "ONE STAGE, NOT DECOMPOSABLE" IS TRUE IN THE BUILD DIRECTION ONLY.**
`DESIGN §2` is right that `AU_RW_L` cannot move before `AU_PQ_NM` has a law. But **the REVERT
direction is asymmetric**: once `AU_PQ_NM` is endogenous, leaving `AU_RW_L`/`AU_W_O` on `AU_PQ` is a
coherent model — it is exactly what the twin has today, a disclosed CPI-for-VA SUBST. ⇒ there is a
**graceful fallback the design did not have**, and it is pre-registered here as **PQ1b**.

---

## §3 PREDICTIONS — bands in the units the instrument reports

| # | prediction | band | instrument |
|---|---|---|---|
| P1 | pilot gate stays ALL PASS | ALL PASS | `gates/pilot_gate_report.txt` |
| P2 | **essentially every leg moves** | **≥ 60 of 136** legs change | `diff_legs.py` |
| P3 | **DIRECTION, price block:** CPI response to a monetary shock **SHRINKS toward zero** in \|.\| | \|new\| < \|old\| on ≥ 4 of the 6 `cpi_inflation_qtr_pp` legs | `equivalence_legs.csv` |
| P4 | the new residual's sample mean matches M3 | **+0.0232 %/q ± 0.010** | `prices_block_report.txt` |
| P5 | `AU_RW_L`'s launch value moves up | **+0.04 .. +0.12** log units | `wages_block_report.txt` |
| P6 | BGP walls hold **with** the carry | ≤ 0.013 / 0.022 / 0.020 %/q | `bgp_coherence_probe_report.txt` |
| P7 | coverage rises | **133 → 150 ± 12** (`~+24` claimed by the driver is an upper bound: rows blocked on the VA spine unlock, rows blocked elsewhere do not) | `check_coverage.py` |
| P8 | Checks **Q, Z, U, M, B, F** fire | each fires and each is **adjudicated with a reason**, none silenced | `run_guard_sweep.sh` |

## §4 CONTROLS — at least one that CAN BE SEEN TO FAIL

**CONTROL A — THE ONE DESIGNED TO FAIL.** Re-run the BGP coherence probe with `res_AU_PQ_C`
**NOT** carried. **PREDICTION: the transition wall BREAKS by ≥ 0.05 %/q** (point estimate 0.068,
M3). ⛔ **If it PASSES, my arithmetic in M3 is wrong and the carry is unjustified — I must then
REMOVE the carry**, not keep it. This control is what stops the carry being a convenience.

**CONTROL B — the swap actually reached the joint model.** `diff_legs` must NOT report 136
IDENTICAL. A no-change result here is the M2PQ-class failure (a block edit that never reached the
aggregate), **not** a clean stage.

**CONTROL C — both duties survive.** In the compiled joint model: `AU_PQ_NM` is read by ≥ 1 live
equation, **and** `AU_PQ` is still read by `AU_PIBAR`, `AU_PI_GAP` and `AU_HH_DIR`. ⭐ `AU_HH_DIR`
**must not move** (DESIGN §1.2, measured).

**CONTROL D — the weights.** `(1−au_omega_pc)*(au_w_c_nm_core+au_w_c_nmk_core)+au_omega_pc = 1` to
1e-12, asserted in `prices.m`. Without it the model has no BGP and every wall would be meaningless.

**CONTROL E — the five ports are READ, not typed.** Each asserted against `pprod` at 1e-12.

## §5 KILL CLAUSES — a stage that trips one is REVERTED, NOT SHIPPED (driver §2.1)

- **K1** pilot gate not ALL PASS ⇒ **revert PQ1 entirely**.
- **K2** any BGP wall breaks **with** the carry ⇒ fall back to **PQ1b** (revert the
  `AU_RW_L`/`AU_W_O` half only, per M5). If a wall still breaks ⇒ **revert entirely**.
- **K3** TOTALGAP/INSIDE worse than **99 / 12** and unattributable ⇒ **PQ1b**, then revert.
- **K4** any ratchet pin (`EIG_PIN`, `zero_loaded_pin`, `pv_literal_hashes`,
  `target_convention_pin`) fires and cannot be adjudicated **with a reason** ⇒ **stop**.
- **K5** CONTROL B reports 136 IDENTICAL ⇒ the stage did not happen; fix the plumbing, do not
  report a result.
- ⛔ **The one case that ends the session: the revert does not restore the green state.**

## §6 WHAT WOULD MAKE ME WRONG

If P3's direction is **backwards** — the CPI response GROWS — then my reading of the frozen
`AU_PI_M` as a damper is wrong, and the `(1−rho_pc)` smoothing is being outweighed by something I
have not identified. That is a finding, and it gets written down before any adjudication.
