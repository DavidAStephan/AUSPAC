# PRE-REGISTRATION — M6 STAGE 8 ITEM E: the two remaining price-level accumulators + the division tilts

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin BEFORE: endo 311 (aux 64) | orig_endo 247 | exo 109 | param 668 | mod_sha1 2e25c50f933a | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30, BEFORE the first edit -->

## §0 WHY THESE FIVE, AND WHY NOT ITEM C

The successor driver's §3C is `pi_ih` + `def_p_IH_level`. ⛔ **I scoped it and it is NOT the cheap
sibling of §1.-216's item C.** `alpha_pih = 0.256`, where `alpha_pib = 0`: the `alpha_pih*piQ` leg
that item C could OMIT as a true zero is, here, one of the equation's largest loadings — larger than
`beta_pih_m` (−0.0318) and comparable to `rho_pih` (0.356). The twin has no `piQ`; its one inflation
rate is a **CPI-for-VA-deflator SUBSTITUTION** (`coverage_map_pin.txt:99`, disclosed at
`build_dbase.m:57`). So `pi_ih` cannot be landed the way `pi_ib` was — it would mean writing a
substitution at a **live 0.256 weight**, which is a modelling decision, not a port.
⇒ **`pi_ih` is deferred to a step that argues that substitution on its own evidence** (see §6).

⭐ **What the scoping DID find is better.** `def_p_M_level` (au_pac.mod:2302) is `blocker NONE`,
reads only `pi_m` and `pibar_au` — both live in the twin — and is the **exact structural sibling of
`AU_P_IB_L`, which §1.-216 landed hours ago.** It is also the object whose absence forced the dropped
ECM legs in `pi_ib` and `pi_ih`, so building it is the first half of paying that debt.

## §1 THE ROWS — five, all read by nothing live

| # | production | line | twin object | block | relation |
|---|---|---|---|---|---|
| E1 | `def_p_M_level` | :2302 | `AU_P_M_L` | prices | **PORT** |
| E2 | `ln_P_star` | :2614 | `AU_P_STAR_L` | prices | **PORT** |
| E3 | `tilt_cst` | :3159 | `AU_TILT_CST` | supply | **PORT** |
| E4 | `tilt_gds` | :3161 | `AU_TILT_GDS` | supply | **PORT** |
| E5 | `tilt_svc` | :3163 | `AU_TILT_SVC` | supply | **PORT** |

⭑ **The tilts are report-only in PRODUCTION'S OWN declarations** (`au_pac.mod:167-172`:
*"report-only: AR(0.95) cumulant of o_cst-weighted demand legs"*), and their only readers,
`yhat_*_rep`, are report-only too. So the twin reproduces production's inertness rather than
manufacturing a channel — the `AU_H_GAP` / `AU_PIQ_PHIL_REP` adjudication.

## §2 ⭐ TRAP 14 APPLIED — THE HAZARD THAT COST §1.-216 A ROW, CHECKED BEFORE THE FIRST EDIT

`sup_rec_E` was reverted because every variable in it sat at the solver's noise floor and the PF
probe's correctness test is RELATIVE. **Each of these five was checked for an O(1) anchor:**

| row | its variables' scale | verdict |
|---|---|---|
| `AU_P_M_L` | `AU_PI_M` O(1), `AU_PIBAR` 0.64, the level accumulates | safe |
| `AU_P_STAR_L` | `AU_PIBAR` 0.64, the level accumulates | safe |
| `AU_TILT_*` | `AU_IB`, `AU_IH`, `AU_IG`, `AU_G`, `AU_X` are **raw LEVELS**, O(10–100) | very safe |

⭑ The tilts read their flow variables inside `log(...)`, so the level itself sets the equation's
scale — seven orders above the `sup_rec_E` case.

## §3 ⭐⭐ TWO EXACT SIMPLIFICATIONS, BOTH MEASURED

1. **`phi_mcapex_dom == m_ib` to every printed digit (difference 0.000e+00)**, so the tilt's C4
   mining-capex add-back annihilates its own subtraction and `dln_ib_m` drops out of production's
   equation. ⭑ **The THIRD such cancellation in this programme** — `AU_Q_NM_DEM_L` and
   `AU_Q_NMK_DEM_L` are the other two. **BOTH LEGS ARE WRITTEN ANYWAY**, on their precedent: Check
   J's class stays visible, and if production ever separates the two values the equation is already
   right.
2. **The tilt's whole demand bracket IS the twin's existing accumulator.** Production's tilt
   subtracts `s_div*(dln_Q_nm_dem − w_qn_nm*g_qnm + theta_dem*yhat_nm_dem(-1))`, and
   `dln_Q_nm_dem` (:3186) **is** `X − theta_dem*yhat_nm_dem(-1) + w_qn_nm*g_qnm` for demand block
   `X`, so the bracket is exactly `X`. The twin's `AU_Q_NM_DEM_L` (`supply.mod:855`) carries
   `X/100 − au_theta_dem*AU_YHAT_NM_DEM(-1)` and **no `g_qnm` term at all**. ⇒ the twin writes
   `diff(AU_Q_NM_DEM_L) + au_theta_dem*AU_YHAT_NM_DEM(-1)`, which is **exact for ANY value of
   `theta_dem`** and reduces correctly at today's 0. ⛔ Written in that two-leg form deliberately
   rather than collapsed to `diff(...)`: collapsing would be correct today and silently wrong the
   day `theta_dem` moves.

## §4 ⛔⛔ A CONTROL I PROPOSED AND MY OWN MEASUREMENT KILLED — BEFORE IT WAS WRITTEN DOWN

I hypothesised that the three tilts **sum identically to zero**: each adds `w_z*o_div_z*(dln_z−g_z)`
and subtracts `s_div_div*X`, so summing over the three divisions should give `w_z*m_z*(dln_z−g_z) − X`,
i.e. zero. `Σ s_div_* = 1` **exactly**, and the partition looked right.

**It is half true, and the half that fails is the interesting half.** Measured:

| leg z | `Σ_div o_div_z` | the `m_z` it should equal | \|diff\| |
|---|---|---|---|
| `ib` | 0.625309159306 | `m_ib` 0.625309159306 | **0.000e+00** |
| `g` | 0.310886456482 | `m_g` 0.310886456482 | **5.551e-17** |
| `c` | 0.487916651318 | `m_cnr` 0.583593099397 | **9.568e-02** |
| `x` | 0.390780321869 | `m_xoth` 0.645614813588 | **2.548e-01** |

⇒ **the tilts do NOT sum to zero**, and the reason is structural: `dln_Q_nm_dem` carries sub-legs the
tilts do not — the dwelling-rent term `s_crent*(m_crent−m_cnr)*dln_k_dw_use` on consumption, and the
resource/agriculture export terms on `x`. **Rule 20 is exactly why this was run before it was
written into a pre-registration**, and it is the second control this programme has killed by
measuring it first.

## §5 PREDICTIONS

| | prediction | kill clause |
|---|---|---|
| **P1** ⭐ | **0 of 136 parity legs change verdict, sign, peak quarter or value.** All five are read by nothing live, in the twin AND in production. | any leg moves ⇒ the inert claim is false for ≥1 row; bisect prices-pair vs tilt-trio |
| **P2** | `orig_endo` **247 → 252**; `exo` **109 → 109 — UNCHANGED**, because not one of the five carries a shock; `param` **668 → 684**. ⭑ **The parameter count was CHECKED, not reasoned:** all 16 new names tested against the 668 compiled twin parameters (0 already present) and all 16 reused names confirmed present. This is the check §1.-216(13) and §1.-212(7) both failed to apply. ⚠ **`aux` NOT predicted.** | a different count means an equation did not land as written |
| **P3** | Check C: COVERAGE **116 → 121**, UNADJUDICATED **144 → 139**; SUBST 30 and PARTIAL 60 unchanged. | — |
| **P4** | Check H: evaluated **135 → 140** (all five are residual-free), **no new H1 row**, pinned rows unchanged. | a new H1 row ⇒ a history does not satisfy its own equation |
| **P5** | `TOTALGAP` **99 AT pin**, `INSIDE` **12 AT pin**, DEFECT 34, UNPORTED 65, Check Z 37. Check B and Check F unchanged. | a ratchet regresses ⇒ default 3.4, and name the legs with `diff_legs.py` |
| **P6** | ⭐ **No new `pf_phase2` finding.** §2's anchor check predicts it; a repeat of §1.-216's wall failure would mean the anchor test is the wrong instrument. | a `pf_phase2` correctness failure ⇒ default 3.6, revert the named row, and §2's test is refuted |

## §6 CONTROLS — every count RUN BEFORE being written here (rule 20)

| id | file | assertion | measured |
|---|---|---|---|
| **E-C1** | `supply.m` | `Σ_div o_div_ib == m_ib` and `Σ_div o_div_g == m_g` to 1e-12 — the partition that DOES hold | 0.000e+00 and 5.551e-17 |
| **E-C1b** | `supply.m` | **and it does NOT hold on `c` or `x`**, asserted as a strict inequality > 1e-3 | 9.568e-02 and 2.548e-01. ⛔ If production ever completes the partition this FIRES, and §4's "the tilts do not sum to zero" has to be re-derived |
| **E-C2** | `supply.m` | `Σ s_div_* == 1` to 1e-12 | 0.000e+00 |
| **E-C3** | `supply.m` | `phi_mcapex_dom == m_ib` — the cancellation, asserted so both written legs stay justified | 0.000e+00 |
| **E-C4** | `supply.m` | **STRUCTURAL** (rule 19, code lines only, word-boundary regexp — never `contains`): each tilt law must contain BOTH `au_theta_dem` and `diff(AU_Q_NM_DEM_L)`, so the two-leg form of §3.2 cannot be silently collapsed | fails today, passes after |
| **E-C5** | `supply.m` | the three tilts MOVE on history (`std > 1e-8` each) — they are deterministic cumulants of live flows, so a zero would mean the demand legs are not reaching them | ⚠ *"it must move"* is legitimate HERE and not at B1: these have no shock at all, so their only content IS the flows |
| **E-C6** | `prices.m` | `AU_P_M_L` and `AU_P_STAR_L` each satisfy their own residual-free law to 1e-12, and each accumulator MOVES | the `AU_P_IB_L` / C-C1 idiom |

## §7 WHAT I AM **NOT** CLAIMING

- ⛔ **NOT** that building `AU_P_M_L` pays the `pi_ib` ECM debt. It supplies ONE of that target's two
  inputs; the other is `pQ_level_nm`, still the missing VA deflator. `pi_ib` stays PARTIAL and
  `def_p_IB_star_level` stays UNADJUDICATED — writing it would need `omega_pib*AU_PQ` at 0.678, the
  same substitution §0 defers.
- ⛔ **NOT** that the tilts reproduce `dln_Q_nm_dem`'s consumption and export legs. §4 measures
  exactly what they omit, and that is production's specification, not the twin's shortfall.
- ⛔ **NOT** that `ln_P_star` is interesting. It is `ln_P_star(-1) + (pibar_au − pi_ss_au)`, a
  two-term deterministic accumulator with one live input, ported because it is production's equation
  and it is free — and because its reader `ln_P` (:2616) needs `pQ_level`, so it will sit inert.
- ⭑ `aux` is **not predicted** (P2).
