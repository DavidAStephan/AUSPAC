# DECISION RULE P67 — STEP 11 under REORDER_RULE_R3 §5: the BELIEF ARCHITECTURE — every remaining PAC companion re-based on PRODUCTION'S belief-VAR laws, state-mapped, as the consumption block already is

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: d1e7a1f3 | written: 2026-08-24, drafted while P63 ran; §0 finalised from P66's result BEFORE the P67 run -->

**PRE-REGISTERED BEFORE THE RUN.** Protocol `REORDER_RULE_R3.md` §2.

## §0 BASELINE = THE P66 TREE — see `FINDINGS_P66.md` §1

## §1 THE OBJECT — the ledger's `UP-belief` row, paid the way P48 paid it for consumption

Production's PAC expectations are minted from ONE belief VAR (`au_pac.mod:2075–2109`, the `b_*`
block); the twin's five remaining PAC companions (prices, employment, dwelling, ib_nm, mining) mint
from each block's OWN AR(1)/SUR laws (diagonal companions — §1.-97: every cross-state `h` is
exactly zero). §1.-149's `eps_pibar_au` DEFECTs and every "belief/realized wedge" attribution are
this object. The recipe is `blocks/consumption.mod`/`.m` (P48, §1.-137): a `structural`
`var_model` whose member laws are production's, with every coefficient READ and every state mapped:

| production belief law | twin state law (companion member) | constants READ |
|---|---|---|
| `b_yhat_nm = λ_q·(-1) − σ_q·(b_i_gap(-1) − b_pi_au_gap(-1)) + δ·b_yhat_us(-1) + φ_g·b_g_gap(-1)` | `AU_Y_GAP = lambda_q·AU_Y_GAP(-1) − sigma_q·(AU_I_GAP(-1) − AU_PI_GAP(-1)) + delta·AU_YHAT_US(-1)/100·? + phi_g_belief·AU_G_GAP(-1)` | `lambda_q` 0.6769, `sigma_q` 0.0042, `delta` 0.0033, `phi_g_belief` 0.0284 (`b_g_gap` = production's fiscal belief state, `rho_g_belief` 0.7399, shared `eps_g` → a twin `AU_G_GAP` belief state driven by `res_AU_G`) |
| `b_i_gap = a1_i·(-1) + a2_i·lag + α_i_belief·b_pi_au_gap(-1) − β_u_belief·(100·b_u_gap)` | as consumption's `AU_I_GAP` law | `a1_i` 0.93, `a2_i` 0, `alpha_i_belief` 0.0294, `beta_u_belief` 0.048 |
| `b_pi_au_gap = λ_pi·(-1) + κ_pi·(Σ w·gaps) + α_pc·(…)` | as consumption's `AU_PI_GAP` law (`kappa_pi_belief` on `AU_Y_GAP(-1)`) | `lambda_pi_belief` 0.2578, `kappa_pi_belief` 5.1182 |
| `b_u_gap = ρ_u·(-1) + okun·(Σ w·gaps)` | as consumption's `AU_U_GAP` law | `rho_u_gap` 0.8261, `au_okun_map` |
| `b_s_gap = ρ_s_belief·(-1) + eps_s` | `AU_S_GAP` belief member (exports/imports no longer PAC — used by the price companion only if a state reads it; none does) | `rho_s_belief` 0.775 |
| `b_yhat_dw_gap = ρ_dw·(-1)` | `AU_HD_GAP` belief member | `rho_dw` 0.945 ⚠ **perceived persistence 0.945 < the §1.-99 ceiling 0.9775 — predicted inside** |
| `rKB_hat = ρ_rKB·(-1) + a_rKB_uc·uc_k_gap/100` | `AU_RKB_GAP` belief member (`rho_rKB_aux` 0.162 on the twin's own 10y gap; `a_rKB_uc`'s user-cost gap absent — disclosed) | `rho_rKB_aux` |
| `b_q_m_gap`, `b_yhat_nmk_gap`, `b_yhat_us` | not twin states of any companion (mining is SIMPLE; the twin has no nmk split; `AU_YHAT_US` is exogenous data) | — |

The wage-inflation belief in the price companion (`AU_PIW_GAP`) stays the twin's AR — production's
`a_pQ_w` loads the REALISED `pi_w_gap(-1)`, not a belief state. Each block's `.m` replaces its
`sur`/`dyn_ols` of the companion laws with `set_param_value` of the READ constants (P48's pattern);
the Design II mints re-run on the new companions; `run_design2_mint`'s WALL 4/5 (the twin's
consumption mint vs production's frozen `h_pac_c_*`) is unchanged; **WALL 6 is predicted from the
perceived persistences** (all ≤ 0.945).

## §2 PREDICTIONS
- **P67-A** chain walls PASS; WALL 6 verdict identical (highest perceived ρ 0.945 < 0.9775).
- **P67-B** PF PHASE-2 PASS (no number).
- **P67-C** Check Z: the `eps_pibar_au` activity DEFECTs (P59's four) move — production's activity
  rises on an anchor step because the belief companions ANTICIPATE the target through `b_pi_au_gap`
  → `b_i_gap` (the real-rate channel); the belief/realized wedge attributions (`UP-belief`, tier 3)
  shrink. Direction predicted, count not.
- **P67-D** dims: + the belief states each companion gains (`AU_I_GAP_LAG` already exists; `AU_G_GAP`
  new), params + the READ constants per block.

## §3 KILL CLAUSES (R3 §2): K1, K2, K4, K6 (WALL 6 predicted from ρ before the run — §1.-99).
