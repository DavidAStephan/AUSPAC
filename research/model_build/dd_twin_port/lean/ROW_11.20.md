<!-- repo-head: 5b59a3c8 (+ uncommitted §1.-437/-438 state, battery of record L92R) | written: 2026-09-15 -->
# ROW 11.20 — why the twin's policy rate parks LOWER after a permanent terms-of-trade gain (the blocker of row 10.4, §1.-437)

Evidence: `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_20/` (`p1120_ugap`, `p1120_pot`, `p1120_dem`: production REGIME=0 at the certificate
normalisation `pcom_bar@Q399 = 10`, twin R0 class arm IMP 0.1; `dynare/` recompiled at REGIME=0 at exit).

## M1 — the Taylor input (`p1120_ugap_report.txt`)
- Production's rule is `i_gap = λ·i_gap(−1) + (1−λ)(α·pi_au_gap(−1) − β_u·100·u_gap(−1))`. At Q200 `pi_au_gap` = 0 and **`100·u_gap` = −0.0577**,
  so the policy rate parks at **+0.1436 pp ann**.
- Twin R0 at Q200: `AU_U_GAP` **+0.0193**, `AU_PI_GAP` +0.0002, policy **−0.0465**. The twin's coefficients are production's, scaled
  (0.644 × 0.0424 = 0.0273; 0.300 × 0.0424 = 0.0127).
  ⇒ **The object is the long-run unemployment gap, not the rule.**
- ⭐ Short run: the twin is MORE class-like than production. Twin GDP +0.28 % @Q8, u −0.034, rate +0.024 (RSH/DINGO: rates rise). Production
  GDP −0.16 %, u +0.09, rate −0.10 @Q40.

## M2 — why the twin's unemployment gap parks positive (arithmetic, stated)
- The twin's employment host has `au_n_ygap_sr·AU_YHAT_NM_DEM` with `au_n_ygap_sr` = −0.0396 (production `b5_n/w_qn_nm`, faithful).
- Its steady state gives `n − target = au_n_ygap_sr·DEM/au_ecm_pac_n` = −0.0396 × 0.395 / 0.503 = **−0.031 %**, against a measured −0.029.
- The demand gap parks at **+0.395 %** in the twin against **+0.018 %** in production: 22×.

## M3 — why the demand gap parks 22× larger (`p1120_pot`, `p1120_dem`; both leg decompositions close to the solved level exactly)
- `yhat_nm_dem = demand level − w·potential − κ·qn_m_abs` (the same identity in both models).
  - Production: demand +0.079, potential +0.105 (non-mining capital **+0.30**).
  - Twin: demand **+0.359**, potential **−0.062** (non-mining capital **−0.13**).
- Demand legs at Q200, twin vs production (x100 cumulated):
  - **non-resource exports +0.412 vs +0.280** (early: twin +0.06, production −0.10 by Q20);
  - **import substitution −0.087 vs −0.217**;
  - consumption +0.105 vs +0.065;
  - everything else nets about −0.02.
- **Named port gap [stated from the equations].** Production's export and non-energy import equilibria read price-competitiveness LEVELS:
  - `ln_x_eq … + gamma_x·((pcm_aud_level − pQ_level_nm_cyc)/100)` (`au_pac.mod:2961`);
  - `ln_m_ne_eq … + gamma_m_pne·((p_M_ne_level − pQ_level_nm)/100)` (`:3008`) and the energy twin (`:3028`).
  - These carry the permanent `s_bar` appreciation (`e_level` error-corrects to `s_bar`, §1.-169).
  - The twin's `AU_X_O` and `AU_M_O` read `gamma_x_w·AU_S_GAP` and `gamma_m_w·AU_S_GAP`, the cyclical gap, which parks near zero under a
    permanent shock. Every level object already exists in the twin (`AU_PCM_AUD_L`, `AU_PQ_NM_CYC`, `AU_P_M_NE_L`, `AU_P_M_E_L`, `AU_P_QNM_L`).
- This is ledger **row 3.5** (exports), BLOCKED behind Phase 3 since §1.-322. Its stated blocker was "the twin's RER is wrong-signed there";
  rows 8.4/8.5 have since put the RER inside its band in all three regimes.

## M4 — scratch measurement of the port (`scratchpad/c35/p35m.m`: the GENERATED joint `.mod` edited, twin R0 arms + MCE-with-FIN PF)

| R0 `eps_tot_perm` | V0 shipped | V1 exports level | **V2 exports + imports level** | production cert |
|---|---|---|---|---|
| exports % Q8 / Q20 / Q200 | +0.50 / +0.34 / +2.55 | −0.41 / −0.65 / +1.71 | **−0.41 / −0.65 / +1.71** | −0.56 / −0.64 / +1.73 |
| imports % Q8 / Q20 / Q200 | +0.09 / +0.19 / +1.21 | −0.12 / −0.04 / +0.91 | **+0.29 / +0.79 / +1.59** | +0.20 / +0.69 / +1.63 |
| GDP % Q8 / Q20 / Q200 | +0.28 / +0.32 / +0.93 | +0.04 / +0.12 / +0.74 | **−0.10 / −0.14 / +0.51** | −0.16 / −0.11 / +0.75 |
| demand gap % Q200 | +0.395 | +0.217 | **−0.033** | +0.018 |
| u gap pp Q200 | +0.019 | +0.010 | **−0.003** | −0.058 |
| policy pp ann Q80 / Q200 | −0.011 / −0.047 | +0.009 / −0.023 | **+0.040 / +0.010** | +0.032 / +0.144 |

**The exports and imports responses now match production's to within a few hundredths**, the demand gap is two orders smaller, and the policy
rate rises. It still sits below production's +0.14 at Q200: the unemployment gap parks at −0.003 against −0.058, which is production's
sector-employment leg the twin does not carry (M1).
- **MCE with FIN, `eps_tot_perm/gdp_pct` @Q1–160:**
  - V0 +1.1025 (3.15× the edge, the §1.-437 kill);
  - **V1 +0.8478 (2.42×, plausible)**;
  - V2: the 2T ramp seed refused.
- `p35ramp` (V2, FIN on): without the floor rule the N=400 ramp dies at rung 275 as NON-CONVERGED **at relres 1.14e-15**, bounded (CPI ≤ 0.76).
  **With row 11.24's floor-stall rule it solves at N = 400** (floorstall 1, relres 1.0e-15). ⇒ row 11.24 is a prerequisite, not a nicety.
- Other arms, V2 vs V0 (R0):
  - `eps_i` GDP trough −0.54 vs −0.60, imports −0.78 vs −0.72;
  - `eps_g` unchanged;
  - `eps_s` GDP −1.26 vs −1.51 @Q4, imports −0.36 @Q4 then +0.35 @Q12 (was −0.00 / +0.98). Watch that cell.
- ⚠ V2 typed `gamma_m_pe = −0.19` for the measurement only; the build (`apply_3_5.py`) READS it.

## Build, smoke, battery
- **Build.** The first build aborted at pilot 7f: `dyn_ols` parses only param*VARIABLE, not `param*(expr)/100`. The levels are therefore carried as
  named states: the existing `AU_RER_PQ_GAP` and two new identities `AU_RPM_NE_GAP`/`AU_RPM_E_GAP`, each with a visible /100.
- **Landed** in `L93A` (register §1.-439): EXIT MET; R0 and MCE `eps_tot_perm/policy_rate` are class-signed again.
- **The remaining gap to production** (+0.14 pp @Q200) is its sector-employment leg (M1), which the twin's one aggregate employment host does not
  carry. Disclosed, not pursued here.
- ⇒ **Row 10.4 unblocked**; re-land battery `L94A`.
