<!-- written 2026-09-28 BEFORE tools/dp2_tier0.m was run (no epsilon measured on any mining arm yet) | R139 -->
# DP2 — the deciding specification of epsilon_mining, named before the measurement

R139 (§1.-679) re-weights the foreign-owned mining slice of the household income anchor to potential's own mining elasticity:
`phi_fo_w_qn_m := au_phi_fo * eps_mining`. The workflow (DP2.1) left open which exogenous forms "the mining-capacity arm". Named here:

- **Arm:** `res_AU_IB_M` (the mining investment PAC host's residual, `diff(log(AU_IB_M)) = … + res_AU_IB_M`) shifted **PERMANENTLY by
  +0.01** (shock_run_arm kind 'level'). Why this one: the slice's argument q is a SUSTAINED mining-capacity gap; a permanent shift of the
  host's residual produces a sustained IB_M level against its target and so a sustained rise in mining capital, AU_QNM_CYC (time-to-build)
  and AU_K (through AU_KB) — mining capacity and nothing else (no labour-supply object moves). A one-quarter innovation decays, so its
  Q100 ratio is a ratio of two small numbers; it is DISCLOSED, not used.
- **Statistic:** eps_mining = 100·Δlog exp(AU_YSTAR_L) / 100·Δq at **Q100**, deviations from the no-shock path of the R0 model on the tree
  as it stands after DP1, q = AU_QNM_CYC − au_ypot_qk·(AU_ELS_L − AU_QM_TREND − au_elsqmt_launch). Rounded to 4 dp.
- **Build value:** `au_phi_fo * eps_mining`, substituted as a literal in `blocks/consumption.m:95` and the `.mod` placeholder. No
  alternative arm, horizon or statistic is tried after the number is known; the eps_tot_perm ratio (0.0875 at Q200 on L164A) is a
  comparison, not a candidate.
