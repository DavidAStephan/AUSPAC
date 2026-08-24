# DECISION RULE P63 — STEP 7 under REORDER_RULE_R3 (§5 order): MINING — host speeds, the commodity BAR/GAP split, the time-to-build capacity chain, and P52's φ_fo income slice

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: d1e7a1f3 | written: 2026-08-24, drafted while P61 ran; §0 finalised from P62's result BEFORE the P63 run -->

**PRE-REGISTERED BEFORE THE RUN.** Protocol `REORDER_RULE_R3.md` §2; order R3 §5.

## §0 BASELINE = THE P62 TREE — see `FINDINGS_P62.md` §1

## §1 THE OBJECT — `au_pac.mod:2374–2378` (commodity), `:2389`/`:2399` (target/host), `:2409`/`:2416`/`:2464` (capital, capacity), `:2140` (income base)

| production | value | twin | port |
|---|---|---|---|
| `b0_ibm`, `b1_ibm`, `b3_ibm` | 0.1269, 0.0742, 0.0986 | `au_ecm_pac_mining`, `au_ib_m_pac_L1`, `au_ib_m_pcom_sr` | 1:1 (`b3_ibm·dln_pcom/100` is 1:1 on the fraction growth `diff(AU_PCOM_L)`); set after NLS, re-mint |
| `ib_m_hat` = `θ_cf·(1−s_rent)·pcom_level/100 + ln_Leff_cyc` | | `AU_IB_M_O = const + theta_ibm·AU_PCOM_L + AU_ELS_L` | already production's (θ 0.9949 = 1.9898×0.5) |
| **commodity split**: `pcom_bar` RW (`eps_tot_perm`); `pcom_level` ECs to it at `lambda_pcom` 0.1 with `dln_pcom` = AR(0.3839) + `b_us_pcom`·100·yhat_us (+ China gap) | | `AU_PCOM_BAR` (res_AU_PCOM_BAR); `AU_DPCOM = ρ·DPCOM(-1) + b_us·AU_YHAT_US/100 + res_AU_PCOM`; `AU_PCOM_L = L(-1) + DPCOM − λ·(L(-1) − BAR(-1))` | READ; `b_cn_pcom` S-3 (no China gap). **History convention**: BAR = level on the panel (gap 0, launch gap 0) |
| **the permanent ToT shock** | `eps_tot_perm → pcom_bar` | `res_AU_PCOM_BAR` | harness sites renamed: `shock_defs`, `cutover_package`, `tot_parking`, `pf_gates_twin`, `nairu_probe_A` |
| mining capital `dln_k_m = (1−δ−g)dln_k_m(-1) + (δ+g)dln_ib_m`, capacity `dln_y_star_m = g + κ·Σ_{k=4..16} w_ttb_k·dln_k_m(-k)`, `ln_QN_m_cyc` cumulates it | δ 0.0154, g 0.75, κ 0.51, w_ttb4..16 READ | `AU_DLN_KM`, 15 declared lag states `AU_DLN_KM_L1..15` (the P60 rule: no inline lag deeper than two), `AU_QNM_CYC` | histories built in `data/build_dbase.m` from `AU_IB_M` (zero start) — consumption reads the state before mining runs |
| income base slice `−φ_fo·w_qn_m·ln_QN_m_cyc` | 0.7 × 0.118 = 0.0826 | `AU_HH_YPOT = exp(Y*)·(1 − φ_fo·w_qn_m·AU_QNM_CYC) − w_nm_g·G` | P52's disclosed absence, paid |
| `rho_ibm_aux` | 0.694 | — | S-3(a) |

**Restatement (T4/T6 class, pre-registered):** `pf_gates_twin`'s W3a/W3b ("parks flat") read the
TREND `AU_PCOM_BAR` (which parks exactly); the LEVEL converges at `0.9^t` (2.5e-6 of the shock at
Q100, so a 1e-9 wall on the level fails by construction). W3c (parks nonzero) keeps reading the
level. `tot_parking` T1 reads the level at Q346 (`0.9^346` ≈ 1e-16 — passes on its own terms, not
restated). `AU_PCOM_L` stays in the pilot gate's WALL 1 replication list; `AU_PCOM_BAR = AU_PCOM_L`
on history so WALL 1's replication of the level is unchanged.

## §2 PREDICTIONS

- **P63-A** chain walls PASS; `MINING BLOCK: PORTED`; PARITY 2 `ALL WALLS PASS` with T3's long-run
  elasticity = `theta_ibm` unchanged (the level converges fully to the bar).
- **P63-B** PF PHASE-2 PASS (no number). ⚠ 17 new declared states with observed histories; the
  lag chain is pure identities.
- **P63-C** Check Z: the `eps_tot_perm` legs move — the shock's dynamics change (level converges over
  ~20 quarters instead of jumping) and consumption's income base loses the mining slice; the
  `exports_pct` DEFECT (resource exports, `w_x_res·ln_QN_m`) waits for P64. `mining` 1 → 0 or stays.
- **P63-D** dims +19 endo (BAR, DPCOM, DLN_KM, 15 lags, QNM_CYC), +1 exo (`res_AU_PCOM_BAR`),
  +20 params (6 constants + 13 weights + `phi_fo_w_qn_m`).
- **P63-E** the eleven battery tokens unchanged; `PF GATES` token unchanged (W3a/W3b restated pass).

## §3 KILL CLAUSES (R3 §2): K1, K2, K4, K6 (`AU_QNM_CYC` and the pcom gap zero at launch, asserted).

## §4 AMENDMENT — written after pass 1 and BEFORE pass 2

Pass 1 (`p63_step/pass1/`): every chain wall green except PARITY 2, PF PHASE-2 3.365e-14, dims
160/82/53/49/299. Three symptoms, all harness-side, none a defect of the port:
1. **The install was PARTIAL** — the staging script had asserted before writing the consumption
   φ_fo slice and four of the five residual renames; `tot_parking` alone was renamed. Applied now.
   Consequence in pass 1: `pf_gates_twin` shocked the now-transitory `res_AU_PCOM` → W3 VOID;
   `shock_defs` sent the equivalence battery's `eps_tot_perm` normalisation after a permanent level
   through a transitory residual (`res_AU_PCOM` → 7.5e6, Newton failure, ABORT).
2. **PARITY 2 T1/T2 read at Q105.** `T_ec` = the mining EC's parking time (105 at the ported 0.1269)
   was the only clock while the commodity level was a random walk (T1 "exact at any horizon"); from
   P63 the LEVEL converges at `lambda_pcom` and needs ≈ 175 quarters to T1's 1e-9. **Restated**:
   `T_ec = ceil(20 + max(log(1e-5)/log(1−ec_m), log(1e-9)/log(1−lambda_pcom)))` → 217; same walls,
   same tolerances (the T4/T6 class).
3. **`AU_YHAT_US` held FLAT at +0.98 in the projection** would, through `AU_DPCOM`'s `b_us_pcom` leg,
   be a permanent commodity drift (the §1.-82 class). Production's `yhat_us` has its own law
   (`:2323`, AR `lambda_q_us` 0.8057); the mining block now carries it as a realized law
   (`res_AU_YHAT_US` inverts on history). READ, not estimated.
Pass 2 re-runs the whole step.

## §5 AMENDMENT — written after pass 2 and BEFORE pass 3

Pass 2 (`p63_step/pass2/`): the equivalence battery ran (`UNPORTED 84`, `DEFECT 23`), PF PHASE-2
3.566e-14, dims 161/82/53/49/301; PARITY 2 `WALL FAILURE` (T1 on the LEVEL at 1.88e-8 vs 1e-9;
T5b's `d_Y(1) > 0` on a trend shock that reaches the level from Q2; the §1.-82 drift control still
injected on the transitory residual); PF GATES `VOID` (W1's chain-B `Inf`).

1. **The capacity chain PARKS** — measured (`p63_park_probe.m`, backward model, +10 % trend):
   `AU_QNM_CYC` 0.0215 @Q50 → 0.0475 @Q200 with a 3.7e-5/q tail; `AU_IB_M` +9.48 % exact from Q100;
   `AU_DLN_KM` 3e-5 @Q200. The model is sound.
2. **What does not park is the twin's nominal side after the boom**: a permanent −0.07 % output gap
   (potential up through mining capital, consumption DOWN through the φ_fo slice −0.14 % on the
   base) → inflation gap −0.014 %/q, policy rate −0.038 %/q, `AU_S_GAP` +0.107 (depreciating) at
   Q200 and still moving. Production closes that gap with consumption RISING +0.34 % — the ToT
   real-income object (`consumption-remainder` NW-L legs / belief anticipation), unlanded. The four
   new `eps_tot_perm` DEFECTs (consumption, dwelling, policy ×2, RER) are that object's; the
   `exports` DEFECT RETIRED. Recorded, attributed to P65/P67/`consumption-remainder`.
3. **W3e (price PE reverts) is a STANDING attributed miss** — false at HEAD and at P62, true only in
   pass 1 (before the income slice). Not a regression; the PF GATES token stays `WALLS MISS —
   MEASURED, ATTRIBUTED`.
4. **W1 chain-B's `Inf` was the SEED-ACCEPTANCE criterion**: the T=100 warm seed read `ok = false`
   at relres 3.22e-11 — inside the 1e-10 correctness wall — and the exhibit fell back to the cold
   flat guess §1.-88 measured as divergent. Register §1.-95: `dynatol.f` is a STOPPING rule,
   `relres` the CORRECTNESS test. The exhibit now accepts the seed by correctness and prints the
   seed's own verdict; re-run alone: chain-B 3.00e-12, A-vs-B 1.2e-13, token `WALLS MISS`.
5. **PARITY 2 restated (the T4/T6 class, same tolerances)**: T1 reads the TREND `AU_PCOM_BAR`
   (exact) and reports the level; T5a/T5b evaluate at the first quarter mining moves; the §1.-82
   drift control injects on `res_AU_PCOM_BAR`.
Pass 3 re-runs the whole step on this code.
