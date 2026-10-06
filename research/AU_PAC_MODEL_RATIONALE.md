# AU-PAC — model rationale, provenance and rulings

Companion to `dynare/au_pac.mod`. **This file is the narrative; the `.mod` is the model.**

## Why this file exists

`au_pac.mod` had grown to 6,050 lines of which **2,581 (43%) were comments**, much of it
long-form: derivations, session history, superseded rulings, measurement records and
multi-page arguments attached to single parameter assignments. That is valuable material and
none of it has been discarded — but it made the model itself unreadable, and a comment is a
poor container for a ruling (it cannot be indexed, linked, or superseded in place).

Split on 2026-08-05. The `.mod` now carries only **what a thing is** — the equation, the
variable, its units and steady state. **Why it is that way lives here**, keyed by the same
parameter or equation name, so `grep` finds it from either side.

The `.mod` is **code-identical** across the split: 3,129 code lines before and after, asserted
line by line, and the full gate battery re-run. See the commit message for the verification.

## Status of the material below

Per `CLAUDE.md`'s truth taxonomy, and it matters here:

| class | status in this file |
|---|---|
| **Model state** (parameter values, wiring, flags) | **NEVER authoritative.** These passages
quote values as at the date they were written. Use `python3 dynare/aux/model_facts.py <name>`. |
| **Measurements** (t-stats, elasticities, IRF peaks) | Pointers only. Follow to the cited
artefact or treat as `[unverified]`. |
| **Rulings** (what is closed, what is ruled out, why) | Authoritative — but
`research/open project issues.md` is the living register and supersedes anything here. |

Much of this is **historical by construction**: it was written across many sessions and was
never rewritten when the model moved. Several passages explicitly record their own
supersession. Read it as a lab notebook, not as a specification.

- Lifted from `au_pac.mod` at `a1a8e0ff`
- `au_pac.mod` sha1 after the lift: `1301c57c0661bbaab910fcb69b7d7b22d5c5646b`
- 150 comment blocks (2104 lines) + 54 over-long trailing comments

> <!-- model-sha1: a0081a2ff6283bd0c71e4e695f7ac94f2df6283e | repo-head: 47d18d3 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-05 -->

## Index

> The index below covers the 2026-08-05 split only. A second lift landed **2026-08-12**
> (`# Lift of 2026-08-12`, near the end of this file) carrying ~190 further sections from
> `au_pac.mod`, `aux/*.mod`, `gates/` and `pins/`. Those are **not** listed here — they are
> keyed by parameter/equation name as `##` headings, so `grep '^## <name>'` finds them.

- [`REGIME`](#regime) — build flag
- [`BEVERIDGE`](#beveridge) — build flag
- [`COMFX`](#comfx) — build flag
- [`sup_rec_E`](#sup-rec-e) — parameter
- [`cap_rec_E`](#cap-rec-e) — parameter
- [`dln_k_dw_use`](#dln-k-dw-use) — parameter
- [`dln_x_res_use`](#dln-x-res-use) — parameter
- [`a_c_PAYG`](#a-c-payg) — parameter
- [`h_pac_c_constant`](#h-pac-c-constant) — parameter
- [`h_pac_ih_constant`](#h-pac-ih-constant) — parameter
- [`sigma_nm`](#sigma-nm) — parameter
- [`sigma_q`](#sigma-q) — parameter
- [`beta_u_belief`](#beta-u-belief) — parameter
- [`kappa_pi_belief`](#kappa-pi-belief) — parameter
- [`beta_u`](#beta-u) — parameter
- [`g_lambdaN`](#g-lambdan) — parameter
- [`alpha_s_pi`](#alpha-s-pi) — parameter
- [`theta_rer_com`](#theta-rer-com) — parameter
- [`lambda_w`](#lambda-w) — parameter
- [`gamma_w`](#gamma-w) — parameter
- [`okun_coeff`](#okun-coeff) — parameter
- [`w_okun_nm`](#w-okun-nm) — parameter
- [`@#endif`](#endif) — section
- [`lambda_rw_lvl`](#lambda-rw-lvl) — parameter
- [`lambda_pcom`](#lambda-pcom) — parameter
- [`lambda_kacc`](#lambda-kacc) — parameter
- [`w_pq_nm`](#w-pq-nm) — parameter
- [`nfa_reval`](#nfa-reval) — parameter
- [`theta_nfa`](#theta-nfa) — parameter
- [`nfa_gdp_ss`](#nfa-gdp-ss) — parameter
- [`beta_s_news`](#beta-s-news) — parameter
- [`theta_dem`](#theta-dem) — parameter
- [`chi_gnmk`](#chi-gnmk) — parameter  *(STAGE P, 2026-08-05)*
- [`chi_inc_norm`](#chi-inc-norm) — parameter  *(STAGE R, 2026-08-05)*
- [`s_inc_dom`](#s-inc-dom) — parameter  *(STAGE R, 2026-08-05)*
- [`ln_QN_gc_target`](#ln-qn-gc-target) — equation  *(STAGE P, 2026-08-05)*
- [`phi_cap_rec`](#phi-cap-rec) — parameter
- [`phi_sup_rec`](#phi-sup-rec) — parameter
- [`phi_msub`](#phi-msub) — parameter
- [`kappa_debt_fiscal`](#kappa-debt-fiscal) — parameter
- [`rho_wealth_smooth`](#rho-wealth-smooth) — parameter
- [`m_c`](#m-c) — parameter
- [`m_ih`](#m-ih) — parameter
- [`m_gi`](#m-gi) — parameter
- [`s_div_cst`](#s-div-cst) — parameter
- [`o_cst_c`](#o-cst-c) — parameter
- [`beta_cost_imp`](#beta-cost-imp) — parameter
- [`b_g_gap`](#b-g-gap) — parameter
- [`b_i_gap`](#b-i-gap) — parameter
- [`rho_pcomgap`](#rho-pcomgap) — parameter
- [`b_u_gap`](#b-u-gap) — parameter
- [`w_x_res`](#w-x-res) — parameter
- [`ln_c_level`](#ln-c-level) — parameter
- [`ln_ib_level`](#ln-ib-level) — parameter
- [`chi_mcapex`](#chi-mcapex) — parameter
- [`i_gap`](#i-gap) — parameter
- [`chi_ivag`](#chi-ivag) — parameter
- [`cf_ibm_gap`](#cf-ibm-gap) — parameter
- [`ib_m_hat`](#ib-m-hat) — parameter
- [`pac_expectation_pac_ib_m`](#pac-expectation-pac-ib-m) — parameter
- [`ag_xag_c`](#ag-xag-c) — parameter
- [`chi_ivm`](#chi-ivm) — parameter
- [`+ w_ttb15*dln_k_m(-15) + w_ttb16*dln_k_m`](#w-ttb15-dln-k-m-15-w-ttb16-dln-k-m) — parameter
- [`dln_y_star_nm`](#dln-y-star-nm) — parameter
- [`dln_y_star_dw`](#dln-y-star-dw) — parameter
- [`mn_xres_c`](#mn-xres-c) — parameter
- [`ln_N_eff`](#ln-n-eff) — parameter
- [`n_c`](#n-c) — parameter
- [`ln_QN_nm`](#ln-qn-nm) — parameter
- [`n_ib`](#n-ib) — parameter
- [`ln_Leff_cyc`](#ln-leff-cyc) — parameter
- [`s_crent`](#s-crent) — parameter
- [`ln_N_nmk`](#ln-n-nmk) — parameter
- [`dln_y_star_ag`](#dln-y-star-ag) — parameter
- [`ln_N_ag`](#ln-n-ag) — parameter
- [`ln_QN_dw`](#ln-qn-dw) — parameter
- [`share_VA_sum_nom`](#share-va-sum-nom) — parameter
- [`share_E_sum_nom`](#share-e-sum-nom) — parameter
- [`q_iad_cnr`](#q-iad-cnr) — parameter
- [`chi_csup`](#chi-csup) — parameter
- [`e_level`](#e-level) — parameter
- [`+ eps_w;`](#eps-w) — parameter
- [`dln_n_star_bar`](#dln-n-star-bar) — parameter
- [`q_iad_xnr`](#q-iad-xnr) — parameter
- [`w_x_ag_val`](#w-x-ag-val) — parameter
- [`chi_xagcap`](#chi-xagcap) — parameter
- [`mu_iad_c`](#mu-iad-c) — parameter
- [`rp_com`](#rp-com) — parameter
- [`chi_iad_ih`](#chi-iad-ih) — parameter
- [`+ eps_s;`](#eps-s) — parameter
- [`- rp_com`](#rp-com) — parameter
- [`mu_iad_ih`](#mu-iad-ih) — parameter
- [`chi_iad_x`](#chi-iad-x) — parameter
- [`tb_gap`](#tb-gap) — parameter
- [`nfa_gdp`](#nfa-gdp) — parameter
- [`rev_res_gap`](#rev-res-gap) — parameter
- [`phi_iad_ig`](#phi-iad-ig) — parameter
- [`ln_x_eq`](#ln-x-eq) — parameter
- [`om_iad_ibm`](#om-iad-ibm) — parameter
- [`mu_iad_e_c`](#mu-iad-e-c) — parameter
- [`gamma_m_pne`](#gamma-m-pne) — parameter
- [`b1_m_ne`](#b1-m-ne) — parameter
- [`beta_m_e`](#beta-m-e) — parameter
- [`@#if (REGIME == 0) || (PVMODE_yh == 0) || (PVMODE_ugap == 0)`](#if-regime-0-pvmode-yh-0-pvmode-ugap-0) — section
- [`LT_M`](#lt-m) — trend var
- [`LT_RW`](#lt-rw) — trend var
- [`prop_H_real_gap`](#prop-h-real-gap) — parameter
- [`parameters`](#parameters) — section
- [`ph_eq`](#ph-eq) — parameter
- [`phi_df`](#phi-df) — parameter
- [`b_pi_au_gap`](#b-pi-au-gap) — parameter
- [`piQ_hat`](#piq-hat) — parameter
- [`pac_expectation_pac_c`](#pac-expectation-pac-c) — parameter
- [`c_hat`](#c-hat) — parameter
- [`ib_hat`](#ib-hat) — parameter
- [`n_hat`](#n-hat) — parameter
- [`pQ_level_nm`](#pq-level-nm) — parameter
- [`pac_expectation_pac_ib_nm`](#pac-expectation-pac-ib-nm) — parameter
- [`diff(ln_ib_level_nm) =  b0_ib*(ib_hat(-1)-ln_ib_level_nm(-1)`](#diff-ln-ib-level-nm-b0-ib-ib-hat-1-ln-ib-level-nm-1) — section
- [`yhat_nm`](#yhat-nm) — parameter
- [`piQ`](#piq) — parameter
- [`pcom_bar`](#pcom-bar) — equation
- [`s_bar`](#s-bar) — equation
- [`b0_c`](#b0-c) — parameter
- [`dln_y_star_m`](#dln-y-star-m) — parameter
- [`dln_y_star_nmk`](#dln-y-star-nmk) — parameter
- [`dln_k_g`](#dln-k-g) — equation
- [`ln_QN_g`](#ln-qn-g) — parameter
- [`ln_N_m`](#ln-n-m) — parameter
- [`ln_K_nm`](#ln-k-nm) — equation
- [`alpha_prop_com`](#alpha-prop-com) — parameter
- [`ln_QN_nmk`](#ln-qn-nmk) — parameter
- [`c_share_sav`](#c-share-sav) — parameter
- [`share_Qm_nom`](#share-qm-nom) — equation
- [`eps_lfpstar`](#eps-lfpstar) — parameter
- [`eps_tot_perm`](#eps-tot-perm) — parameter
- [`pcm_f_level`](#pcm-f-level) — equation
- [`p_fuel_usd_level`](#p-fuel-usd-level) — equation
- [`dln_prod`](#dln-prod) — parameter
- [`u_gap`](#u-gap) — equation
- [`u_star_gap`](#u-star-gap) — parameter
- [`dln_emprate`](#dln-emprate) — parameter
- [`dln_h_star`](#dln-h-star) — parameter
- [`dln_lfp_star`](#dln-lfp-star) — parameter
- [`u_meas_rep`](#u-meas-rep) — parameter
- [`u_hat_bev`](#u-hat-bev) — equation
- [`v_gap`](#v-gap) — equation
- [`ln_YEN`](#ln-yen) — equation
- [`inc_out_gap`](#inc-out-gap) — equation
- [`nfa_bar`](#nfa-bar) — parameter
- [`dln_x`](#dln-x) — equation
- [`dln_x_res_cap`](#dln-x-res-cap) — equation
- [`dln_x_ag_cap`](#dln-x-ag-cap) — equation
- [`iad_ne`](#iad-ne) — equation
- [`iad`](#iad) — parameter
- [`iad_e`](#iad-e) — equation
- [`ln_m_ne_eq`](#ln-m-ne-eq) — parameter
- [`pi_c`](#pi-c) — parameter
- [`yhat_dom`](#yhat-dom) — parameter
- [`iv_stock`](#iv-stock) — equation
- [`iv_ag`](#iv-ag) — equation
- [`iv_m`](#iv-m) — equation
- [`ln_Q_div`](#ln-q-div) — equation
- [`dln_Q_nm_dem`](#dln-q-nm-dem) — equation
- [`yhat_nm_dem`](#yhat-nm-dem) — parameter
- [`tilt_cst`](#tilt-cst) — equation
- [`dln_Q_nmk_dem`](#dln-q-nmk-dem) — equation
- [`rw_gap`](#rw-gap) — parameter
- [`ln_rw_level`](#ln-rw-level) — parameter
- [`tau_G`](#tau-g) — parameter
- [`b_F`](#b-f) — parameter
- [`b_G`](#b-g) — parameter
- [`tau_stamp_gap`](#tau-stamp-gap) — parameter
- [`to_gap`](#to-gap) — parameter
- [`d2y_gap`](#d2y-gap) — parameter
- [`fwstock_gap`](#fwstock-gap) — equation
- [`lfp_star_gap`](#lfp-star-gap) — parameter
- [`a_pQ_w`](#a-pq-w) — parameter
- [`rho_pQ_aux`](#rho-pq-aux) — parameter
- [`rho_c_aux`](#rho-c-aux) — parameter
- [`beta_cl`](#beta-cl) — parameter
- [`w_cpi_food`](#w-cpi-food) — parameter
- [`rho_nt`](#rho-nt) — parameter
- [`a_to_r`](#a-to-r) — parameter
- [`alpha_wtH_tau`](#alpha-wth-tau) — parameter
- [`kappa_c_gn`](#kappa-c-gn) — parameter
- [`b0_ib`](#b0-ib) — parameter
- [`shocks;`](#shocks) — section
- [`eps_q`](#eps-q) — variable
- [`eps_ih`](#eps-ih) — variable
- [`shock_groups(name=ops);`](#shock-groups-name-ops) — section
- [`'Measurement'      = eps_u_meas;`](#measurement-eps-u-meas) — section

---

## REGIME

*build flag*

<sub>from `au_pac.mod` block comment, pre-split line 3</sub>

```text
=== EXPECTATION REGIME ============================================================================
REGIME selects how expectations form (set per run: dynare au_pac.mod -DREGIME=N):
  0 = VAR    : all expectations backward (n_exp=0). PRODUCTION / FORECASTING DEFAULT.
               Belief rate = monotone AR(1) at rho=0.85 (a1_i).
  1 = MCE    : full model-consistent expectations -- all PV objects + PAC blocks forward. IRF/scenario option.
  2 = HYBRID : financial markets only forward (pv_i, pv_i_uip, pv_r_lh_gap). IRF/scenario option.
```

## BEVERIDGE

*build flag*

<sub>from `au_pac.mod` block comment, pre-split line 21</sub>

```text
BEVERIDGE: labour-market vacancy block. Two variants (both default OFF, bit-identical when knobs=0):
  0 = OFF (DEFAULT) -> BIT-IDENTICAL to production; no new vars/eqs/shocks in any regime.
  1 = DMP  -> free-floating vacancy AR; tightness theta=V/U + Cobb-Douglas job-finding f. Feedback:
             tightness->wage (kappa_theta), job-finding->employment-ECM speed (b_f_n).
  2 = PEER-A buffer-stock -> vacancies = UNMET LABOUR DEMAND = kappa_buf*(n_hat-ln_n_level) around an
             equilibrium v* (vstar_gap, tied to the NAIRU via bev_slope). Vacancy-FILLING friction
             (q_gap, falls with tightness) buffers employment (b_fill_n) -> damps unemployment at
             order 1. Right cyclical vacancy sign (a contraction lowers desired employment -> V falls).
  Shared objects (u_hat_bev/theta_gap/f_gap/u_meas_bev/eps_v) exist for BEVERIDGE>=1.
  Verify: DYN_FLAGS="-DREGIME=2 -DBEVERIDGE=2" matlab ... -batch "check_bk".
  DEFAULT = 2 (PEER-A buffer, PRODUCTION 2026-07-08). Recursive at knobs=0 (kappa_theta=b_fill_n=0)
  => core is BIT-IDENTICAL to the pre-block model in every regime; only adds the vacancy/tightness/
  convex-u diagnostic objects. The state-dependent buffering (u floor) lives in forecast_optcontrol.m.
```

## COMFX

*build flag*

<sub>from `au_pac.mod` block comment, pre-split line 37</sub>

```text
COMFX: fast commodity-NEWS channel into the FX risk premium. Register 4.3 (impact-timing gap).
  research/sessions_archive/session_2026-07-26/C1_commodity_timing_mechanism.md. New AR(1) state rp_com driven by
  dln_pcom (the commodity price GROWTH rate, not the level pcom_gap), entered into s_gap QUASI-
  DIFFERENCED so rho_s does not re-accumulate it (rp_com's own persistence rho_rp_com carries it,
  not the RER's rho_s=0.775). Two new parameters (beta_s_news, rho_rp_com), one new state, NO new
  shock (driven by dln_pcom, already exogenous to the AU block for eps_pcom).
  0 = OFF (DEFAULT) -> BIT-IDENTICAL to production: no new var, no new params, no new equation,
      no change to s_gap, in ANY regime. Gated via @#if (not a zero parameter) because rp_com is a
      NEW STATE -- a zero-coefficient default would still change the model dimension and append a
      root to the spectrum even when inert; @#if excises the block and guarantees literal
      bit-identity of the preprocessed model.
  1 = ON  -> adds the rp_com wedge (see the s_gap block, calibration section, steady_state_model).
      Activation is a LIVE IRF-MOVING change: requires the full three-regime BK battery +
      repin_irf + derive_*_pins + C18 + RDP re-pin before it may become the shipped default.
  PHASE-A ESTIMATION VERDICT (2026-07-26, data/pac_blocks/estimate_comfx_news.m / results_comfx_news.txt,
  local projection of the RER gap on the AU-exogenous US$ commodity-price surprise, HAC Newey-West):
  K4 (significance/magnitude on the 1993Q2+ sub-sample) DOES NOT fire -- b_0(1993Q2+) = +0.1838,
  HAC t = +2.20, comfortably inside the data band [0.062,0.166] the spec anticipated. BUT K5 FIRES:
  the whole-profile weighted AR-decay fit (h=0..12, inverse-HAC-variance weights) implies
  rho_rp_com = 0.90 > the 0.85 kill threshold (b0=0.1511; a naive h=1..8 log-linear fit is even
  higher / non-decaying). Per the spec's binding kill criteria (C1 report S5.4), K5 firing means
  the estimated impact response is NOT fast-decaying "news" -- it behaves like a PERSISTENT/LEVEL
  channel, i.e. beta_s_tot (a CLOSED item) in a different functional form, and the news framing is
  falsified on its own identifying assumption. THE SPEC'S OWN PHASE-A INSTRUCTION (S6 step 3) READS:
  "Evaluate K4 and K5 now. If either fires, stop and record the verdict against S4.3. Do not wire."
  and its S5.4 table maps K5 explicitly to ABANDON ("the ruling reverts to REJECT/do-not-wire"), as
  distinct from K4's DORMANT (keep block, beta=0, disclose). THIS BLOCK WAS WIRED ANYWAY, on an
  explicit implementer-task instruction that superseded the spec on this one point ("wire the
  mechanism regardless of the default... apply the kill criterion honestly and leave the channel
  wired-but-off with the failure documented" -- session_2026-07-26 dispatch). That instruction did
  not anticipate the wire/no-wire fork the spec's own K5 branch creates; readers should treat K5
  having fired as open tension for the principal to resolve, NOT as a closed adjudication. The
  calibration below carries the spec's S3.3/S4.2 activation values (beta_s_news=0.0395,
  rho_rp_com=0.35 -- the moment-matched residual against the RF target, S4.2) exactly as S3.5 edit
  site 3 specifies, so that DYN_FLAGS="-DCOMFX=1" reproduces the activation experiment reported in
  the session deliverable byte-for-byte. COMFX=0 (default) is bit-identical regardless of these
  values (the whole block, params included, is preprocessed out). DO NOT flip COMFX's default to 1
  without the principal first re-adjudicating the K5 finding above -- on the spec's own logic this
  is presently an ABANDON-grade result, not a DORMANT one, and shipping it as default-on would
  smuggle a re-badged beta_s_tot (closed item) past the closed-item rule.
  M6 ADDENDUM (2026-07-26, dynare/au_pac.mod L3081 = the PVMODE_iuip==1 branch of [name='s_gap'] wiring fix,
  research/blocks/trade_fx/m6_2026-07-26/M6_diagnosis.md):
  the s_gap PVMODE_iuip==1 branch (REGIME=1/2) now carries a genuine "- beta_s_tot * pcom_gap" level
  channel in ALL THREE regimes (it previously carried none in REGIME=1/2). The marginal case for
  ALSO shipping COMFX default-on as a second, K5-failed, level-like channel is correspondingly
  WEAKER, not stronger -- M6 did not open a gap that COMFX would need to fill; it closed the one
  gap COMFX's Q1-magnitude argument was partly standing in for (see beta_s_news comment below). This
  REINFORCES the existing DO-NOT-SHIP-AS-DEFAULT instruction above; it creates no new action here and
  re-opens nothing in the K5 verdict.
  Verify (CORRECTED 2026-07-26, final-verifier pass -- the command previously written here was
  WRONG and produced a silent false PASS): check_bk.m does `flags = getenv('DYN_FLAGS')`, which
  REPLACES its default '-DREGIME=2' rather than appending to it. So
  `DYN_FLAGS="-DCOMFX=1" ... check_bk` runs REGIME=0 (the .mod default), reports max|eig|=1.000000,
  and PASSES against the HYBRID band without ever having built the HYBRID model. Always pass the
  regime EXPLICITLY alongside COMFX:
    DYN_FLAGS="-DCOMFX=1"            matlab -sd dynare -batch "check_bk_var"   (VAR / REGIME=0)
    DYN_FLAGS="-DREGIME=2 -DCOMFX=1" matlab -sd dynare -batch "check_bk"       (HYBRID)
    DYN_FLAGS="-DREGIME=1 -DCOMFX=1" matlab -sd dynare -batch "check_bk"       (full-MCE)
  MEASURED with COMFX=1, 2026-07-26 (all three at their committed default-off values, i.e. the
  block-triangularity argument -- spectrum(augmented) = spectrum(current) u {rho_rp_com} -- is now
  RUN, not inferred): VAR 1.000000, HYBRID 1.087599 (band <= 1.088043), full-MCE 2.216785
  (band <= 2.221267). K1 (gate breach on activation) DOES NOT FIRE.
```

## sup_rec_E

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 119</sub>

```text
Expenditure-side counterpart of the IS-residual sector shocks eps_q/eps_nmk (fraction, SS=0, I(0)), report-only: enters ln_Q_E as its own first difference so the G5 wedge cancels out of sd_gap (Stage E 2026-08-04)
```

<sub>from `au_pac.mod` block comment, pre-split line 4707</sub>

```text
===== STAGE E (2026-08-04): the IS-RESIDUAL expenditure counterpart =====
SCOPING RESULT THAT MOTIVATED THIS, measured at the post-Stage-A/post-content-split model
(sd_gap_irf_decomp_report.txt, shock list extended this pass). The identity programme had been
tuned on eps_i/eps_c/eps_g, which are now at +6.2%/+2.3%/+2.3% -- and which are almost NONE of
the problem. Unconditional sd_gap variance shares and E over-responses:
    eps_pcom 32.1% (+36.9%) | eps_m_ne 22.8% (+20.3%) | eps_cn 8.1% (+34.5%)
    eps_s 7.2% (+63.8%) | eps_q 7.2% (-117.6%) | eps_q_m 5.0% (-117.6%) | eps_ag 1.4% (-117.6%)
eps_i does not reach the top 15. For eps_q the wedge is 99.9% G5 and for eps_q_m/eps_ag it is
99.9% G3a, with G1 (content) and G2 (imports) at ~4% each AND CANCELLING. So the remaining
break is NOT content coverage -- it is that sector output moves with no expenditure
counterpart at all. (MARGINAL_SPEC_v2.md item 16 recorded the same mis-targeting a day earlier
-- "eps_i is 3.6% of sd_gap variance; dominant drivers eps_pcom 23.5%, eps_m_ne 16.9%
untouched" -- and it was not actioned. Recorded again here so it is not missed twice.)

WHAT THIS FIXES, and why it is a statement of fact rather than a device. eps_q is the E-SAT
**IS residual**: it is declared in the 'Private demand' group (:5250) and enters yhat_nm at
:2746 alongside the domestic demand aggregate yhat_dom. It is UNEXPLAINED DEMAND. It reaches
the realised identity gap as +w_qn_nm*eps_q (:3963) and therefore raises GDP-P, while the
expenditure accumulators -- built from named components only -- never see it. But a demand
residual IS expenditure by construction; the model simply does not say WHICH component moved.
Booking it on the expenditure side states an accounting fact. eps_nmk is its non-market twin
(:4013 "mirroring market eps_q").
⚠ A FALSIFIABLE COMMENT WAS WRONG AND IS CORRECTED at the ln_Q_div note below: it described
eps_q as "supply-driven VA". The shocks block classifies it as private demand and the equation
it enters is a demand aggregate. The mis-labelling is why this sat unfixed as a "supply" problem.

SCOPE, DELIBERATELY NARROW. This covers eps_q/eps_nmk ONLY -- the demand-residual class, where
the counterpart is definitional. It does NOT cover eps_q_m / eps_ag (G3a), which are GENUINE
SUPPLY shocks (q_m_gap is a supply AR around capacity, :2749; ag is weather). Their honest
counterpart is behavioural -- a mining/agriculture output change must show up as exports or
inventories -- and the machinery for it partly exists (w_x_ag=0.10, and ln_x_eq reads mining
CAPACITY ln_QN_m but not mining OUTPUT, which is precisely why an eps_q_m output-gap shock
moves no exports). Booking a reconciliation line for them instead would paper over a missing
channel rather than state a fact, so it is NOT done here. G3a remains OWED and is now the
largest single identified break in the model.

FORM: a pure LEVEL term, not an accumulator -- unlike cap_rec_E this is I(0), because what it
mirrors (w_qn_nm*eps_q in the gap LEVEL) is itself I(0). ln_Q_E adds its first difference, so
the level contribution is exactly +w_qn_nm*eps_q + w_qn_nmk*eps_nmk, which is what G5 subtracts.
SS = 0 (shocks are mean-zero), so SS-neutral. ln_Q_E is report-only by reference graph, so this
is BK-inert by the same argument Stage A verified -- the falsifier is that check_bk_var must
come back bit-identical.
DISABLE SWITCH: phi_sup_rec = 0 reproduces the pre-Stage-E model bit-identically.
```

## cap_rec_E

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 120</sub>

```text
Expenditure-side mirror of the production-side demand-to-potential ECs (fraction, SS=0), report-only: enters ln_Q_E as its own first difference so the theta_dem/theta_dem_nmk drain cancels out of sd_gap (Stage A 2026-08-04)
```

<sub>from `au_pac.mod` block comment, pre-split line 4682</sub>

```text
=== GDP-E (expenditure approach), built as a PROPER output GAP to reconcile with GDP-P ====
Full-coverage import-netted expenditure-GDP LEVEL minus the same aggregate potential ln_QN -> reconciles up to the
statistical-discrepancy gap sd_gap: stationary BY the theta_E error-correction and NOT small -- its std is 0.84x the
output gap's own, and 1.4x-7x the ABS E-vs-P counterpart depending on which comparator (published SD, chain-volume
direct, scale-free, or innovation-matched) is used. Measured 2026-08-03; panel:
research/model_build/accounting_identities/sd_gap_2026-08-03/sd_gap_data_benchmark.py; leg attribution: diagnostics/sd_gap_decomp_report.txt.
Report-only. Govt enters as w_gc + w_gi (= w_g by Check H (g)) -- the full expenditure concept, unlike yhat_dom's market slice.
STAGE A (2026-08-04, research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/SPEC.md §4): + the cap_rec_E EC MIRROR below.
```

<sub>from `au_pac.mod` block comment, pre-split line 4691</sub>

```text
EXPENDITURE-SIDE MIRROR of the production-side demand-to-potential error corrections. The market and
non-market demand accumulators (dln_Q_nm_dem, dln_Q_nmk_dem) each carry a -theta_dem*gap(-1) drain, so
ln_Q's growth is a DAMPED version of the VA-content demand it aggregates. ln_Q_E carried no counterpart,
which put the whole drain into the statistical discrepancy: measured group G4, 50% of sd_gap at the eps_i
peak and 85% at the eps_g peak (diagnostics/sd_gap_irf_decomp_report.txt, 2026-08-04). Subtracting the
same drain inside ln_Q_E cancels G4 from sd_gap identically and makes it a NAMED, VISIBLE line in a
contributions chart instead of an unexplained residual.
THIS IS A RECONCILIATION LINE, NOT AN ECONOMIC MECHANISM. The right home for the drain is behavioural
(excess demand over domestic capacity met by imports, or the EC moved into the component equations);
both create a new LIVE reader of yhat_nm_dem and are blocked by register §1.-4 (HYBRID band slack
0.0396% of level, third widening prohibited -- gates/check_bk.m:100). Staged, not final: SPEC.md §5 Stage C.
Reads the LIVE theta_dem/theta_dem_nmk (never a typed copy). SS=0. Backward accumulator on predetermined
states, feeding only ln_Q_E, which is itself report-only -> no BK surface change (falsifier: check_bk_var
must return BIT-IDENTICAL). phi_cap_rec=0 reproduces the pre-2026-08-04 model bit-identically.
```

## dln_k_dw_use

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 200</sub>

```text
Stage H: the RENT-volume flow the production identity and the iad twins read. = dln_k_dw + chi_csup*(yhat_dw_gap - yhat_dw_gap(-1)), i.e. dwelling-STOCK growth alone at chi_csup=0 and stock+utilisation (== total rent volume) at chi_csup=1. SS=0.
```

<sub>from `au_pac.mod` block comment, pre-split line 3816</sub>

```text
STAGE H: the RENT-VOLUME flow the production identity and both iad twins read. dln_k_dw alone
is dwelling-STOCK growth, which is the right driver for rent only while utilisation is fixed;
once eps_q_dw moves dwellings OUTPUT, rent volume moves with it and the extra consumption must
be routed at rent content. Identical to dln_k_dw at chi_csup=0 (bit-identical disable).
```

## dln_x_res_use

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 201</sub>

```text
Stage G: the resource-export flow the production identity and the iad twins ACTUALLY read. = dln_x_res_cap + chi_xsup*eta_xm*(q_m_gap-q_m_gap(-1)), i.e. capacity-only at chi_xsup=0 and full OUTPUT (== dln_x_res) at chi_xsup=1. SS=0.0.
```

<sub>from `au_pac.mod` block comment, pre-split line 4426</sub>

```text
STAGE G: the resource-export flow that the production identity and BOTH iad twins read.
Identical to dln_x_res_cap at chi_xsup=0 (bit-identical disable) and to dln_x_res at
chi_xsup=1. Written as capacity-plus-gap rather than as a switch between two variables so
intermediate values are meaningful and the sweep machinery can dial it.
```

## a_c_PAYG

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1024</sub>

```text
CES dual cost coeffs: pinned by CES calibration, NOT free params
[D25 Stage 2 tombstone, 2026-07-25] aggregate CES duals gamma_ulc=0.2848 ((1-alpha_k)*sigma_ces) and
gamma_uck=0.2330 (alpha_k*sigma_ces) PRUNED: dead since the sector split -- the LIVE VA-price duals are
gamma_ulc_nm/gamma_uck_nm (alpha_nm=0.35, sigma_nm=0.5366). alpha_k pruned with them (see tombstone at its old calibration site).
```

## h_pac_c_constant

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1029</sub>

```text
=== PAC c block policy function (frozen belief-VAR projection) ===
Several states carry EXACTLY-ZERO loadings (ibar, pi_us_gap, pibar_us, wt_H_real_gap below): structural
(anchors forecast-out of the gap PV; US-side/wt_H are terminal nodes). The explicit zeros are emitted by
the regen pipeline so the frozen policy function stays self-documenting; do not hand-prune them.
```

## h_pac_ih_constant

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1059</sub>

```text
=== PAC ih block policy function (frozen belief-VAR projection) ===
T3 (2026-07-04 industry-PAC audit): h_pac_ih_* are DEAD in every regime -- the live REGIME=0/2 ih expectation
is the ANALYTICAL kappa form (kappa_pac_ih, growth-neutral), REGIME=1 the MCE recursion. Kept declared and
regen-patched only as the belief-vintage record; deleting requires a patch_hpac block-list edit.
```

## sigma_nm

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 1078</sub>

```text
non-mining CES substitution elasticity; loads user-cost target ib_hat  [sector re-pin 2026-07-10: synced to estimate_ces_2026_sector gate-fallback, was 0.545; FD est 0.34 fails [0.4,0.6] gate both under linear and denton]
```

## sigma_q

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 1081</sub>

```text
belief-IS rate slope, MODEL UNITS. IMPOSED (reclassified from CALIBRATED, A1 sigma_q IV/SVAR review 2026-07-25, research/model_build/ll_production/long_horizon_2026-07-25/A1_sigma_q_iv_design.md SS10): the single-equation slope is unidentified by the gap-on-rate simultaneity (b2_c doctrine), and no in-repo instrument is both relevant (max first-stage F=6.01<10) and excludable (every candidate -- commodity, world demand, TWI/term-spread -- has a model-wired direct channel per au_pac.mod's own equations); the AR 95% set [-0.090,+0.095] and 2SLS span [-0.062,+0.084] both straddle 0 and are NOT decisive because invalid instruments make AR a confidence set for the wrong parameter. Correcting the prior provenance: the cited ESAT "percent-native posterior 0.0555 even under a 0.0648-pinning prior" is prior-dominated (posterior sd 0.0047 vs effective prior sd 0.005; lambda-sensitivity 0.0640/0.0552/0.0306 at lam=0.1/0.2/0.5) and unrestricted HAC OLS is 0.0016 (t=0.10) -- neither is data support for the value. Value is instead PINNED by the belief-live transmission-consistency inversion sigma_q = LR*(1-lambda_q)/25 with LR*=0.3250% (the sustained belief-IS gap under a 100bp rate shock), which is a theory/consistency target under project policy, not a free calibration. CLOSED (adjudicated 2026-07-25, companion-space doctrine -- research/model_build/ll_production/stages012_2026-07-25/Q3_doctrine_ruling.md): sustained-gap pin KEPT. LR*=0.3250% is a BELIEF-INTERNAL consistency target -- the live model's DC gain is exactly 0 (LR-neutral), so LR* has no live counterpart and must not be described as live long-run transmission. Trough-matching (fixed point 0.00799017, 1.90x) REJECTED: metric undefined under REGIME=1 (sigma_q inert); first-order self-defeating (live trough shallows 3.4%); collapses lambda_companion -42%, fails Leg D ~1.7x, forces kappa_w->606; regen h-loading effects (-14..-29%) dominate and oppose first-order deltas. Leg D admissible band: sigma_q in [0.004163, 0.004294].
```

## beta_u_belief

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 1110</sub>

```text
NATIVE percent-units value (= 9.90/100; the ESAT-BVAR 2026-07-03 posterior 0.0992 was promoted ROUNDED to 9.90 model units -- the committed product 9.90 is the invariant, so the native literal is 0.099, NOT 0.0992). x100 fraction-class bridge now EXPLICIT in the b_i_gap eq (100*b_u_gap) -- B13 Phase 1, 2026-07-25; 0.099*100==9.90 IEEE-exact (asserted at edit). CONTEMPORANEOUS b_u_gap: ~the LR-matched live response, stable under the triangular A0 (was explosive under lag-1 feedback; superseded the 2.73 compromise). NB: the six aux/aux_*.mod h-generators keep their own 9.90 literals (frozen companion vintage, numerically identical product) -- do NOT "sync" them.
```

## kappa_pi_belief

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 1114</sub>

```text
belief Phillips slope, MODEL UNITS (percent-native +0.0513 x100). IMPLICIT-x100 seam DELIBERATELY KEPT (B13 Phase 2 adjudicated 2026-07-25): an in-equation 100* bridge would be an algebraic identity forcing NO regen, but this literal is the FROZEN companion vintage, guard-pinned by check_belief_sync.m Tier 1a against aux_consumption.mod kappa_pi=5.1182; re-expressing it natively requires touching the insulated belief-VAR generators (no-touch) or the guard. Re-express only at the next deliberate belief regen. ESAT-BVAR 2026-07-03: wrong-signed -0.0336 fossil RETIRED; belief inflation rises with the belief gap
```

## beta_u

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 1125</sub>

```text
NATIVE OLS value, %/q per 1pp u-gap; the x100 fraction-class bridge is now EXPLICIT in the Taylor rule (100*u_gap(-1)) -- B13 Phase 1, 2026-07-25. Bit-identical to the pre-bridge literal: 0.644*100==64.4 IEEE-exact (asserted at edit). HISTORY: the B1 value 0.644 (impact-matched Okun-equiv beta_i/|okun_coeff|=0.0837/0.13, derived in PERCENT units) rode the class seam at ~1/100 strength (effective ~2.6bp p.a. per 1pp; MODEL_HISTORY:715 "effective output response ~nil"); deep-review M2 (2026-07-03) rescaled the LITERAL to 64.4 = 0.644 x100; B13 Phase 1 (2026-07-25) moved the x100 into the equation as a visible bridge and restored the OLS literal. Intended response unchanged: 0.644 %/q per 1pp (~2.6pp annual, MARTIN-class).
```

## g_lambdaN

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1231</sub>

```text
[D25 Stage 2 tombstone, 2026-07-25] alpha_k = 0.45 (gross aggregate BGP capital share, ABS 5204 T48) PRUNED:
dead in every live equation since the 2026-06-25 Harrod-neutral unification (g_prod = g_lambdaN) and the
sector-gamma takeover; its only readers were the dead aggregate gamma_ulc/gamma_uck (pruned, see their
tombstone) and the OFFLINE levels_ss.m Jorgenson K/Y closure, which now carries a local alpha_k_legacy=0.45.
Live CES share is alpha_nm = 0.35 (gross factor-payment concept, internally consistent). The Jorgenson-vs-
accumulation K/Y wedge (18.19q vs 6.22q) is a disclosed risk-premium feature in levels_ss_report.txt, NOT an error.
[PART-C correction, 2026-07-25] figure updated from the tombstone's original 17.65q: the offline
levels_ss.m wacc formula was missing the (1-omega_x) term-premium load factors carried in the
compiled SS (au_pac.mod steady_state_model, ~L3640); fixing that (unrelated to D25 pruning) moved
the real user cost and hence the Jorgenson K/Y from 17.65q to 18.19q. Accumulation closure (6.22q) unchanged.
=== balanced-growth trend rates (%/quarter) ============================================
Master Harrod-neutral g_y = g_lambdaN + g_pop. lambdaN = labour-augmenting (Harrod-neutral) technology, so
labour productivity grows at g_lambdaN (NOT g_lambdaN/(1-alpha): that Hicks conversion was retired 2026-06-25,
consistent with the labour-augmenting CES and the dln_prod fix). All real-aggregate LR drifts pinned to g_y.
```

## alpha_s_pi

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 1246</sub>

```text
relative-inflation (PPP) loading on s_gap. RE-CALIBRATED 0.05->0.01 (2026-07-03, deep-review M2 follow-up): this leg's loop gain = alpha_s_pi x consumer ERPT, and the C1 units fix raised effective ERPT ~100x -- at 0.05 the FX-CPI loop was underdamped (VAR-regime s_gap swung -0.79 -> +1.36 and the depreciation lobe pushed peak |pi_au| POSITIVE, +0.054 %/q, after a hike). 0.01 keeps meaningful PPP anchoring with near-symmetric residual lobes (diag_sgap_loop.m sweep). alpha_s_nfa left at 0.002: the sweep shows the NFA/reval leg is STABILISING (removing it worsens the swing).
```

## theta_rer_com

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 1251</sub>

```text
PERMANENT Dutch-disease real appreciation: the equilibrium RER trend s_bar = -theta_rer_com*pcom_bar appreciates (s_bar<0, model sign s up=DEPRECIATION) with the permanent commodity-price trend. =0.107 = the cointegrating ln_TWI~ln_pcom LEVELS elasticity (estimate_rer_commodity.m). Routed into the I(1) export/import LEVEL targets (ln_x_eq/ln_m_*_eq) + e_level ONLY -> the stationary s_gap/growths are untouched (no moment blow-up).
```

<sub>from `au_pac.mod` block comment, pre-split line 1440</sub>

```text
the cumulative Q13 appreciation; most of the eventual response is carried by the
endogenous NFA/FEER stabiliser (-alpha_s_nfa*(nfa_gdp(-1)-nfa_bar(-1))), NOT the
UIP/monetary-reaction channel (sweep_beta_sgap.m).
CORRECTED 2026-07-26 (C1 commodity-timing investigation, register 4.3;
research/sessions_archive/session_2026-07-26/C1_commodity_timing_mechanism.md S1.3): this comment
previously said "the UIP/monetary-reaction channel carries the transitory commodity
appreciation" -- that is FALSE, re-measured this session via rho_s-accumulated
term-by-term attribution of a 10pp eps_pcom IRF. Cumulative share of the Q13
appreciation, REGIME=0 (VAR) MEASURED: NFA/FEER 63.3%, direct beta_s_tot 21.2%, real-long
UIP 10.1%, PPP 3.3%, UIP-PV (alpha_s_uip) only 2.1%. The UIP-PV leg contributes EXACTLY
ZERO on impact (belief-VAR lag structure) and stays small throughout; it does not "carry"
this channel. RE-VERIFIED 2026-07-04 (industry-PAC audit F6 -- finding REFUTED): the audit
read the direct coefficient alone (~1/80 of theta_rer_com) and concluded the commodity-FX
link was dead. The re-sweep shows the TOTAL response at 0.0003 is 10% pcom -> s_gap -4.66%
peak (ratified band ~-5%), carried mostly by the endogenous NFA/FEER channel (see above,
not UIP); even 0.0010 overshoots (-7.2%), and the AR(1)-consistent 0.024 gives -112% (the
direct leg DOUBLE-COUNTS a channel that is already live).
Do NOT raise this coefficient on cointegration arithmetic; sweep the TOTAL, not the leg.
M6 WIRING FIX (2026-07-26, dynare/au_pac.mod L3081 = the PVMODE_iuip==1 branch of
[name='s_gap']; research/blocks/trade_fx/m6_2026-07-26/M6_diagnosis.md):
the attribution above was REGIME=0-only because the PVMODE_iuip==1 branch (REGIME=1
full-MCE, REGIME=2 HYBRID) carried NO "-beta_s_tot*pcom_gap" term at all -- an unratified
implicit zero, not a swept value. M6 added the identical term to that branch (VALUE
UNCHANGED at 0.0003, not re-litigated). Re-measured Q13 attribution in REGIME=2 (HYBRID)
POST-M6: direct beta_s_tot ~15%, NFA/FEER ~78% -- still NFA/FEER-dominated, MORE so than
REGIME=0, because this branch also lacks rho_s accumulation (deliberately -- see the
s_gap block comment) so the direct leg's own cumulative footprint is smaller here by
design. This does NOT change beta_s_tot's value or the "sweep the TOTAL, not the leg"
instruction below, which was and remains a REGIME=0 calibration methodology.
```

## lambda_w

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1262</sub>

```text
Wage Phillips: re-estimated 2026-06-30 on AENA per employee (Average Earnings, National Accounts = COE/employment)
-- a wage RATE (total COE is a wage BILL and cannot be used). Constrained OLS, 126 obs 1993-2024. AENA q/q is
NOISY (bonus/redundancy/timing): low persistence (raw AR(1)=0.06; constrained own-lag 0.36 PRE-BUG-FIX -> 0.4979
after the 2026-07-24 dln_prod correction), NO CPI indexation (gamma_w wrong-signed -> 0; still bound at zero on
corrected code), slack weak (insignificant on u_hat t=-1.6, marginal on pv t=-2.3).
```

## gamma_w

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1268</sub>

```text
pre-fix 0.356 came from the log-of-logs dln_prod bug (fix-fleet A3; all 4 wage estimators fixed);
corrected unconstrained 0.5056 t=6.46. kappa_w numerator UNTOUCHED by this fix (it comes from
a DIFFERENT, earlier estimator run -- see kappa_w's own comment for the true provenance and
the disclosure that lambda_w/gamma_w (this 24-Jul AENA run) and the kappa_w numerator
(30-May synthetic-ULC run) are NOT from the same estimation).
```

## okun_coeff

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1275</sub>

```text
ESTIMATED/ESAT-BVAR; corrected 2026-07-26, W1 wage-anchor-provenance investigation,
research/sessions_archive/session_2026-07-26/W1_wage_anchor_provenance.md). TRUE PROVENANCE of the 0.3432
numerator: constrained OLS (quadprog QP), estimate_wage_phillips_constrained.m,
commit 3829d8b, 2026-05-30, run on the THEN-CURRENT synthetic-ULC pi_w regressand
(pi_w = diff(log(ulc))*100, retired as spurious on 2026-06-30 / 061fcb7). The ESAT-BVAR
(estimate_esat_bvar.m, created 2026-07-03, 34 days LATER, contains NO wage equation)
supplied ONLY the PV normalisation lambda_companion via diag_pv_u_scale.m -- it never
supplied this numerator. That "ESAT-BVAR" attribution was FALSE and is corrected here.
CALIBRATION TARGET (disclosed, since no current AENA estimator identifies this slope --
every current-vintage specification's 95% CI contains both 0.3432 and 0): the RBA
first-year year-ended-CPI comparator band -0.10...-0.25pp (repin_irf.m), which requires
the contemporaneous slack slope X >= 0.208 (kappa_w >= 212 under the current companion
lambda=0.09800361). 0.3432 (kappa_w=351.7) sits comfortably mid-band; every current
AENA-estimated candidate (X=0.0595-0.2591, kappa_w=61-264) either fails the band or barely
scrapes it, and the closest current candidate (row 1, X=0.2591) is also the LEAST
structurally valid specification (unrestricted OLS, returns wrong-signed lambda_w=-0.104,
gamma_w=-0.333). DISCLOSURE: lambda_w=0.4979 and gamma_w=0 above come from a DIFFERENT
estimator run (24-Jul-2026 AENA constrained) than this numerator (30-May-2026
synthetic-ULC constrained) -- the live equation mixes two estimator vintages on two
regressands, which was previously undisclosed.
contemporaneous-gap slope is 0.3432 %/q per pp (x100 fraction rescale = 34.32, the documented
units fix); the slope is APPLIED to the PV, and under the companion
pv_u_gap = lambda x contemporaneous u (companion-simulated OLS;
dynare/aux/diag_pv_u_scale.m) -> kappa_w = 34.32/lambda. Same slope-on-PV
arithmetic as the FR-BDF convention (paper H.6 step ii: ~125 under the old companion).
gamma_w=0 means kappa_w carries the nominal slack response.
F2 RE-DERIVE (2026-07-04 industry-PAC audit): employment-weighted belief-Okun shrinks the
pv_u_gap scale -> lambda 0.1298 -> 0.0976 (corr 0.664) -> kappa_w = 34.32/0.0976 = 351.7
(was 264.4). Slope-on-u is UNCHANGED at 34.32; only the PV normalization moved.
ADJUDICATED KEEP 2026-07-25 (Q3_doctrine_ruling.md): realised R0 MATCH6 slope 37.4973 is
shock-mix-conditional (LOO [33.53,42.01]; +eps_w -> 30.34); companion space is the pin --
do not re-pin to 315.7717.
```

## w_okun_nm

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1308</sub>

```text
F2 (2026-07-04 industry-PAC audit): belief-Okun combination weights = EMPLOYMENT relevance (share_n_j x LR
employment-output elasticity), NOT VA weights -- the old w_qn combination gave dwellings a wage-expectation
employment channel that does not exist live (ln_n_level has NO dwellings leg) and over-weighted mining ~3x.
nm 0.644x1.0 / nmk 0.31x0.2538 / m 0.02x0.2414, normalized to sum 1 over the available belief states so
okun_coeff keeps its estimated aggregate scale for common-cycle variation. Dwellings = 0; agriculture excluded
(no belief state -- weather-blind beliefs by design). MUST match the six aux generators (check_belief_sync).
```

## @#endif

*section*

<sub>from `au_pac.mod` block comment, pre-split line 1347</sub>

```text
  q_gap<0 when tight => slows hiring => excess demand stays as vacancies => BUFFERS unemployment.
  CALIBRATED (default 0): the reduced-form dlnE-on-q_gap(-1) coef (-1.51) is PROCYCLICALITY, not
  the structural filling friction (slack coincides with downturns) -> not identified without
  matching-flow data. Set a small POSITIVE value to activate the buffer (b_fill_n=0.10 halves the
  +100bp monetary u response, smoothly -- irf_bev2_test). Do NOT use the -1.51 reduced-form value.
```

## lambda_rw_lvl

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1358</sub>

```text
H1 (2026-07-04 ECB-MC alignment Stage 2): LABOUR-SHARE LEVEL ANCHOR. Pre-fix the real-wage LEVEL relative to
productivity was I(1) (rw_gap is a flow; no wage-level object existed) -- a permanent wage or markup shock moved
the labour share forever, where ECB-MC pins the wage level to a productivity x price target (C_CER_TAR).
ln_rw_level cumulates rw_gap (percent-class, SS=0); pi_w error-corrects to it at lambda_rw_lvl.
ESTIMATION (estimate_ecbmc_alignment_stage1, gate G1 BORDERLINE): AU labour share ADF -2.36 (1993+, 10% crit
-2.58), EC speed 0.111 (half-life 5.9q). Evidence borderline -> landed SMALL at 0.03 (~1/4 of the point
estimate, same size as the flow leg); promote toward 0.111 if the cointegration firms up in future vintages.
PROMOTED 0.03 -> 0.055 (2026-07-04 close-out, estimate_lshare_break): DF-GLS on 1993+ clears 10%
(-1.89 vs -1.62; misses 5% by 0.06) -- the borderline plain-ADF was a POWER issue, not a masked break
(Perron-A break-ADF at 2005Q1 FAILS, dummy -0.0035 ~ nil). Pre-registered rule: 10% pass -> half the
1993+ point estimate = 0.111/2 = 0.055. Full promotion to 0.111 still awaits a 5% pass.
RE-TESTED on the 2026Q1 ABS vintage (2026-07-24 refresh, n=267): DF-GLS 1993+ = -1.91 (was -1.89) --
closer but STILL SHORT of the 5% -1.95; verdict PROMOTE_HALF unchanged, stays 0.055 per the rule.
Next re-test at the next ABS vintage; if 5% ever passes, the E4 companion-state promotion below is REQUIRED.
One EC suffices to anchor the single I(1) labour-share wedge; the symmetric pQ-side ULC-level leg is DEFERRED
(would touch the central VA-price PAC/companion for the same wedge -- see the comparison doc P1).
pQ-side DATA VERDICT (2026-07-04 close-out, estimate_pq_ulc_ec): the price side does NOT error-correct
the labour share in AU data (gamma_ulc_lvl t=+0.30, 1993+) -- markup restoration runs through WAGES, not
prices (consistent with AU wage-setting institutions). The wage-side EC is the sole anchor BY DATA, not
just by design.
```

## lambda_pcom

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 1379</sub>

```text
P3 (2026-06-25): EC speed of pcom_level toward the trend pcom_bar. =0.10 -> half-life ~6.6q (~1.6yr): empirical range (estimate_pcom_meanrev.m: HP-deviation half-lives 1.3-4.8yr) AND moment-consistent (check_moments: at 0.05 the slower cycle over-inflated yhat_au/s_gap; 0.10 holds s_gap at its ~4x baseline). Was (1-rho_pcomgap)=0.255 (~0.6yr, far too fast).
```

## lambda_kacc

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1400</sub>

```text
lambda_kacc: capital-stock ACCELERATOR (PEER-A Tobin's-Q style; ADOPTED 2026-06-25). Adds
  +lambda_kacc*((ln_N_eff+ln_lambdaN)-ln_K_nm)(-1) to the non-mining business-investment ECM = a
  stock-disequilibrium feedback (capital below CES-desired k*=1 -> invest more) = the PEER-A `a4*(q-1)`
  Tobin's-Q channel that the FR-BDF/ECB-BASE flow-target (and AUSPAC pre-2026-06-25) structurally LACK
  (FR-BDF documents its own ~40yr BGP convergence as the consequence). Keyed off the EXOGENOUS desired
  capital => gap=0 at SS (SS-neutral) AND desired excludes actual K => NO capital->output->target
  self-reinforcement => lambdaN->GDP stays 1:1 (threads the needle the 2026-06-23 k*=0 fix couldn't).
  =0.05 CALIBRATED: AU data weakly identifies the speed (capital-gap coef right-signed but imprecise/
  insignificant; estimate_capital_accelerator{,_v2}.m) so a small value -> ~5yr capital half-life (was ~7).
```

## w_pq_nm

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 1419</sub>

```text
non-mining-market weight in composite VA-price level. Tier-3 FIX (2026-07-03): +0.0035 = the missing agriculture price slice (ag VA rides pQ_level_nm, as in share_Qag_nom) -- the four weights now sum to 1.0000 exactly (was 0.9965) and the piQ_dom denominator (1-w_pq_m)=0.8834 equals the actual non-mining mass. Other weights untouched (additive wiring; no renormalisation).
```

## nfa_reval

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1470</sub>

```text
nfa_reval = FX valuation loading on the NFA stock (measured ~+45% of GDP net foreign-currency exposure).
S1 RETRACTION (2026-07-27): this comment previously claimed the "Whole NFA block is REPORTING-ONLY
(feeds nothing live) -> zero IRF." That is FALSE and was contradicted 30 lines below (nfa_gdp,
:3125) even before this fix. What IS reporting-only: the CONSUMPTION/wealth leg (kappa_nfa=0 in
wealth_gap, :3680) -- nfa_gdp does NOT reach consumption. What is LIVE: the alpha_s_nfa FEER
competitiveness stabiliser below (-alpha_s_nfa*(nfa_gdp(-1)-nfa_bar(-1)) in s_gap, both PVMODE_iuip
branches) is NOT reporting-only and is quantitatively dominant -- it carries 63.31% of the Q13
commodity appreciation in REGIME=0 and 78.09% (HYBRID) / 84.25% (full-MCE) post-M6. See
research/sessions_archive/session_2026-07-27/B_m7_feer.md for the full attribution.
```

## theta_nfa

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1480</sub>

```text
2026-07-30 (research/sessions_archive/session_2026-07-30/B_theta_nfa_vs_alpha_s_nfa.md §4.2): it
sits beside flow legs (tb_gap, inc_out_gap feeding nfa_gdp, :3185) that are
QUARTERLY-GDP class (no /4 bridge). A dedicated FX-revaluation regression could not
adjudicate the unit class (t=+1.46 quarterly-class / consistent-looking annual-class
read too, R^2=0.044, too weak to settle it) -- open ticket, not resolved here.
```

## nfa_gdp_ss

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1486</sub>

```text
half-life arithmetic is correct: ln0.5/ln0.95=13.51q). NOT report-only: nfa_gdp's
mean-reversion speed shapes the LIVE alpha_s_nfa FEER leg in s_gap (see the
retraction note above nfa_reval). Only the kappa_nfa=0 wealth/consumption leg is
reporting-only. ⚠ CLOSED-BY-OMISSION, NOT CLOSED-BY-DECISION (2026-07-30,
research/sessions_archive/session_2026-07-30/B_theta_nfa_vs_alpha_s_nfa.md): this comment carries no
identification claim, and none was ever made -- but three independent AU-data routes
now agree the value is rejected, all on the FAST side: accounting-identity drag
0.0141 (se 0.0010), structural regression with flow coefficients free 0.0153 (se
0.0060, +5.8 sigma from 0.05), model-consistent gap-NLS toward nfa_bar(theta) 0.0130
(se 0.0011, half-life 53.0q); SSR at 0.05 is 8.0-8.7x the profile minimum across all
three pcom_bar smoothings tested. NFA/GDP is a unit root on every ADF spec tested
(t in [-0.54,+0.42] vs 5% crit -2.88/-3.43) and a Bohn test finds no CA response to
the lagged NIIP (t=+1.56 / -0.87) -- so the BEHAVIOURAL content of theta_nfa is not
identified at all; only its accounting counterpart (the nominal-GDP denominator
drag) is. Moving theta_nfa toward its measured value makes the FEER over-response
WORSE, not better (G_FEER proportional to 1/theta_nfa: 0.8116 -> 3.1214 at
theta_nfa=0.0130), so theta_nfa is NOT the locus for the M7/alpha_s_nfa over-
response question -- see alpha_s_nfa's own comment below. Do not read "0.05" as a
ratified value; it has never been swept or estimated, only inherited.
```

## beta_s_news

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1511</sub>

```text
COMFX commodity-NEWS FX risk-premium wedge -- register 4.3 (impact-timing gap). See the @#ifndef COMFX
block near the top of the file for the full rationale, the exact s_gap wiring, and the PHASE-A K4/K5
verdict (K5 FIRES: implied rho_rp_com=0.90 from the estimated LP profile, i.e. the "news" framing is
NOT fast-decaying and is falsified on its own identifying assumption -- see that comment for the full
disclosure and the resulting DO-NOT-SHIP-AS-DEFAULT instruction).

New state: rp_com = rho_rp_com*rp_com(-1) + beta_s_news*(dln_pcom/100);  (fraction class, SS=0). The
/100 is the visible percent->fraction bridge (dln_pcom is %/q; rp_com and s_gap are fraction class,
0.01=1pp), per the two-class units doctrine -- NOT folded into beta_s_news.
Entered into s_gap QUASI-DIFFERENCED, -(rp_com - rho_s*rp_com(-1)) in the REGIME=0/PVMODE_iuip==0
branch, so the wedge's net contribution to s_gap is exactly -rp_com_t (decays at rho_rp_com, immune
to re-accumulation by rho_s=0.775); and -rp_com in the PVMODE_iuip==1 branch (REGIME=1/2), which has
no rho_s*s_gap(-1) term (rho_s==0 there), so the degenerate form is the correct algebra.

CALIBRATION -- SUPERSEDED 2026-07-27 (S3 landing, Phase-A estimation). Original moment-match,
kept for audit history: the model's existing beta_s_tot channel delivers a Q1 s_gap elasticity of
+0.0188 pp/pp against an RF comparator of +0.0624; beta_s_news was set to the residual required to
hit that target given a measured within-period GE loop gain of 1.1035:
    beta_s_news = (0.0624 - 0.0188) / 1.1035 = 0.0395   [SUPERSEDED -- see beta_s_news= line below]
That comparator (0.0624) has since been RETRACTED (-> 0.22-0.27, impact TWI-level-per-ln-pcom
elasticity; the model's own undershoot is ~12x, not ~3.3x). See
research/sessions_archive/session_2026-07-27/A_comfx_phaseA.md.
NOTE (added 2026-07-26, M6): the "+0.0188" premise above is REGIME=0-measured and was, at the time it
was written, silently assumed to hold everywhere. It did not: pre-M6, the PVMODE_iuip==1 branch
(REGIME=1 full-MCE, REGIME=2 HYBRID) had NO beta_s_tot term at all and delivered Q1 = -0.0134 (wrong
sign). Measured with COMFX=1 PRE-M6: R0 +0.062352 | R1 +0.028948 | R2 +0.030095 -- the residual
calibration hit the RF target only in REGIME=0 and under-delivered by ~52% in the two IRF/scenario
regimes. Measured with COMFX=1 POST-M6 (dynare/au_pac.mod L3081, the PVMODE_iuip==1 branch of [name='s_gap'], wiring fix; beta_s_tot value
UNCHANGED at 0.0003): R0 +0.062352 | R1 +0.061926 | R2 +0.062976 -- M6 does NOT invalidate the OLD
calibration's internal logic; it REPAIRS the premise the calibration silently assumed. See
research/blocks/trade_fx/m6_2026-07-26/M6_diagnosis.md.

S3 RE-ESTIMATION (2026-07-27, Phase-A, research/sessions_archive/session_2026-07-27/A_comfx_phaseA.md): DIRECT
finite-distributed-lag estimation on dln_pcom (spec DT, filter-free cumulated dln_twi, 1993Q2+,
N=133) gives beta0 = 0.2206 (HAC se 0.0739, t=2.99), implying beta_s_news = 0.1829 (se 0.0670);
corroborated by spec D (dln_pcom lags, primary spec) at beta_s_news = 0.2163 (se 0.1152, t=2.02).
The committed 0.0395 is REJECTED at ~5% ((0.1829-0.0395)/0.0670 = 2.14 se) and was in any case a
moment-match to the now-retracted comparator. beta_s_news is repointed to the tighter-se estimate
(0.1829) below, for correct provenance -- but NOT SHIPPED LIVE: COMFX's default STAYS 0 (this
whole @#if block is preprocessor-excised at default; see the ACCEPTANCE note below), because
activation at this magnitude FIRES kill criterion K6 (see below).

rho_rp_com is UNIDENTIFIED -- do NOT read 0.35 below as an estimate. K5 (the old "0.85 decay
threshold" test) is RETIRED as mis-specified: it fitted A*rho^h to overlapping local-projection
points that supply no joint covariance, hence no statistic (A_comfx_phaseA.md S5). Its
replacement, K5', uses a proper HAC joint covariance and FIRES: impact-window point estimates
0.360 (se 0.328, spec D) / 0.466 (se 0.214, spec DT) on the decisive 1993Q2+ window; 27-cell range
across specs/windows/lag-lengths 0.30-0.93; whole-profile range 0.39-0.99. The 0.85 threshold and
the 0.35 working value BOTH sit inside nearly every 95% CI -- a threshold rule on a parameter with
this standard error has no power. rho_rp_com THEREFORE STAYS 0.35 numerically (unchanged, not
re-litigated) but is relabelled UNIDENTIFIED: never print 0.35 (or any other value) as if it were
an identified point estimate. MANDATORY: any future activation of this block must be swept over a
[0.35, 0.90] sensitivity band for rho_rp_com, not run at a single point.

K6 KILL CRITERION FIRES at the estimated magnitude (beta_s_news=0.2163), in ALL THREE REGIMES:
activation flips the sign of the committed commodity->CPI impact pin, pi_au Q1 +0.1116 -> -0.1082
%/q (R0); +0.1193 -> -0.1006 (R1); +0.1115 -> -0.1081 (R2). K3 (Q4-elasticity ceiling) also fires
in REGIME=0 at this magnitude. This is the reason COMFX cannot be activated at the correctly-
estimated magnitude without first fixing the commodity->CPI impact pass-through (a separate,
larger project) -- see A_comfx_phaseA.md S9/S11 for the disposition and reopening conditions.

ACCEPTANCE: with COMFX at its default (0), this whole @#if block is excised by the preprocessor,
so beta_s_news/rho_rp_com never enter the compiled model and the system stays BIT-IDENTICAL to
COMFX-absent. Verified 2026-07-27 (serial run, COMFX undefined): check_bk_var max|eig| = 1.000000.
```

## theta_dem

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1598</sub>

```text
demand-potential cointegration: dln_Q_nm_dem -= theta_dem*yhat_nm_dem(-1) error-corrects demand to potential
so the residual stays stationary under permanent trend shocks too. SS-safe (yhat_nm_dem SS=0).
HISTORY (2026-08-02, register §1.-4): briefly 0.15 for a few hours — with the ib SR accelerator on the identity-gap
LEVEL, theta_dem was the load-bearing damper of the b3_ib multiplier-accelerator loop and 0.15 was the minimal
all-real-spectrum value. Superseded the same day by the ECB-BASE GROWTH-form accelerator (see the ib host), which
removes the loop at source: 0.05 is again spectrum-clean (evidence/gapfix/v_gf_005 all-real; v_gf_015 shows the
double-damped 0.15+growth combination is too shallow, yhat -0.296). theta_dem's remaining duties are the ORIGINAL
ones: long-run demand-to-potential and demand-to-VA reconciliation (sd_gap closes with no permanent leak).
```

## phi_cap_rec

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1609</sub>

```text
STAGE A SWITCH (2026-08-04, research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/SPEC.md §4): scales the cap_rec_E
expenditure-side mirror of the theta_dem/theta_dem_nmk demand-to-potential drains. 1 = mirror ON (the drain
cancels out of sd_gap and becomes the named cap_rec_E line); 0 = reproduces the pre-2026-08-04 model
BIT-IDENTICALLY (the phi_mcapex_dom=0 precedent). Not an estimated elasticity -- a disclosed reconciliation
switch, to be retired to 0 when Stage C makes the drain behavioural (SPEC.md §5).
```

## phi_sup_rec

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1615</sub>

```text
STAGE E SWITCH (2026-08-04, SPEC.md §4i): scales the sup_rec_E expenditure counterpart of the
eps_q/eps_nmk IS residuals. 1 = counterpart ON (the G5 wedge cancels out of sd_gap and becomes
the named sup_rec_E line); 0 = reproduces the pre-Stage-E model BIT-IDENTICALLY. Like
phi_cap_rec this is a disclosed reconciliation switch, not an estimated elasticity, and it is
retired to 0 if/when the residual is allocated to named expenditure components behaviourally.
```

## phi_msub

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1621</sub>

```text
===== STAGE F SWITCH (2026-08-04): IMPORT SUBSTITUTION INTO DOMESTIC VA =====
THE DEFECT, measured. In the all-shock identity census (sd_gap_irf_decomp_report.txt) the two
worst shocks in the entire model are the import shocks: eps_m_e at 265% and eps_m_ne at 183% of
their own output effect. eps_m_ne at IMPACT is the clean statement of what is wrong:
    -w_m*ln_m  = -0.2185 pp      (imports jump, GDP-E falls)
    c, ib, ih, g, x = 0.0000     (no demand component moved)
    iv_gap     =  0.0000         (nothing went into inventories)
    yhat_au    = -0.0000         (domestic value added did not move AT ALL)
Imports rose, nobody bought them, and nothing was displaced. That is an accounting
impossibility: an autonomous import rise must be matched by a fall in domestic VA
(substitution), a rise in some final demand component, or inventory accumulation. The model
has the import RESPONSE (gamma_m_ne = -0.40 on the RER, plus eps_m_ne) but NO
import-substitution channel into domestic VA at all.

THE OBJECT. Imports have a demand-driven part and a substitution part, and the model already
separates them cleanly: ln_m_ne_eq = beta_m_ne*ln_d_iad_ne + (relative-price terms), where
ln_d_iad_ne accumulates the demand index iad. So IMPORT PENETRATION
    m_pen_ne = ln_m_ne_level - beta_m_ne*ln_d_iad_ne   (SS=0; both accumulators are SS=0)
is exactly "imports relative to the demand they serve", and its flow is
    d_pen_ne = dln_m_ne - beta_m_ne*iad
which by the dln_m_ne equation equals b0_m_ne*m_ne_gap(-1) + b1_m_ne*dln_m_ne(-1) + eps_m_ne,
i.e. precisely the NON-demand terms. Written in the subtracted form rather than the expanded
one deliberately: the subtracted form stays correct if the import equation is ever re-specified,
the expanded one would silently stop matching (CLAUDE.md: make it self-asserting, not stale).

THE COEFFICIENT IS ONE, AND IT IS AN IDENTITY, NOT A CALIBRATION. Consider $1 of spending
switched from a domestic good to an imported one. Final demand is unchanged; M rises $1; so
GDP-E falls $1. On the production side the domestic good is no longer made: its domestic VA
(m+n ~ 0.63) is lost AND its intermediate imports (~0.37) are no longer bought. Net imports
therefore rise 1 - 0.37 = 0.63 and domestic VA falls 0.63 -- ONE FOR ONE against the NET import
change, which is what w_m*dln_m measures. So the displaced VA is -w_m*(w_m_ne*d_pen_ne +
w_m_e*d_pen_e) with a unit coefficient. phi_msub scales it only as a disable switch.

ALL TO MARKET, NONE TO NON-MARKET. Imports compete with tradeables, which are market-sector
output; non-market VA is public health/education/administration and is non-tradeable. So the
whole displacement is routed to dln_Q_nm_dem and dln_Q_nmk_dem is untouched.

WHAT IT DOES NOT DO: it is zero under a pure demand shock (imports then rise exactly with iad,
so d_pen = 0), which is why it does not disturb the demand-driven shocks that already close.
DISABLE SWITCH: phi_msub = 0 reproduces the pre-Stage-F model bit-identically.

✅ BUILT, MEASURED, AND LIVE (2026-08-04). It was disabled for part of that day because it
    broke the old derived eigenvalue band; THAT BAND NO LONGER EXISTS -- gates/check_bk.m now
    separates determinacy (bk_ok) from drift (drift_ok, a pinned two-sided tripwire), on the
    evidence that determinacy holds to max|eig| = 1.1183 (~75x beyond the band). Measured:
    max|eig| 1.088646 -> 1.089327 alone, i.e. +0.000681 = +0.0625% of the jumper root's level;
    -> 1.089898 with the export content split (:2057) also live, n_exp == nsfwrd == 3
    throughout. VAR and full-MCE both PASS (2.216627, essentially unmoved), so this is
    specifically the beta_uip jumper -- a LARGER displacement than the export split's +0.0532%.
    EIG_PIN.R2 re-pinned to 1.089898 with these two changes.

MECHANISM, MEASURED not inferred (msub_mechanism_probe.txt):
    ON, everything compiled ................ 1.089327   (+0.000681)
    ON, gamma_m_ne = gamma_m_e = 0 ......... 1.088505   (-0.000142)  <- BELOW the OFF baseline
    ON, b0_m_ne = b0_m_e = 0 ............... 1.088612   (-0.000034)
    ON, b1_m_ne = b1_m_e = 0 ............... 1.089349   (+0.000702)  <- unchanged
  The ENTIRE cost is the s_gap content of the import ECM target ln_m_ne_eq's
  gamma_m_ne*(s_bar/100 + s_gap) leg. Sever it and the channel is net STABILISING. The own-lag
  read costs nothing. Note the term's algebra is purely PREDETERMINED (the bracket reduces
  identically to b0*m_ne_gap(-1) + b1*dln_m_ne(-1) + eps), so this is decisive evidence that
  BEING LAGGED DOES NOT MAKE A READ CHEAP -- what matters is whether the read variable is
  coupled to the UIP loop. Third independent confirmation of the ROOT_DISPLACEMENT_RULING.md §3
  rule, after the export split's b3_x probe and the mining output-vs-capacity pair.

NO CHEAPER FORMULATION IS AVAILABLE, and no report-only shortcut exists. Routing only the
non-RER part of import penetration would drop the relative-price substitution channel, which is
the economics the fix exists to capture. And unlike Stage A / Stage E, the missing information
is on the PRODUCTION side, not the expenditure side -- GDP-E is already correct here (imports
really did rise), so booking a reconciliation line in ln_Q_E would be wrong, not merely staged.

STATUS: LANDED alongside the export content split, on the discharged §1.-4 adjudication.
```

## kappa_debt_fiscal

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 1630</sub>

```text
debt-stabilising transfer-rule speed (tau_G error-corrects to debt target w_G_ss). RENAMED 2026-06-28 from kappa_debt to break a name collision with the housing net-equity weight (was silently overridden to 0.3 by the later au_pac.mod assignment; fiscal block is report-only).
```

## rho_wealth_smooth

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 1633</sub>

```text
AR(1) persistence on all four sector net-worth laws (w_F, w_G, w_H, w_N). The complementary (1-rho_wealth_smooth)=0.02 is the steady-state pull weight. Promotes the literal 0.98/0.02 hard-coded in those equations (A6-fiscal-literal-naming 2026-07-23).
```

## m_c

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1746</sub>

```text
F2 market-VA-content coefficients — CLOSURE-RESCALED (DERIVED, not free literals: raw io_bridge pins x s_m,
s_m = w_qn_nm/S). S = the dln_Q_nm_dem coefficient a uniform permanent +1 in ALL demand-growth channels (six
legs AND dln_ib_m, via the :~1716 aggregation identity) picks up, incl. the C4 net mining-capex term.
S = w_qn_nm holds BY CONSTRUCTION (~1e-13): a permanent LEVEL shift injects no transient wedge into
yhat_nm_dem. BASIS NOTE: these rescaled values are chain-volume-consistent contents, no longer the
nominal_basic_price io_bridge coefficients; raw 2021-22 pins live in data/io_bridge_coefficients.csv.
On any io_bridge re-pin, re-derive s_m — guarded by dynare/aux/check_weight_closure.py (pre-commit Check H).

===== PHASE 1 (2026-08-04): s_m 0.985389 -> 1.004045, and s_m STOPS BEING A FUDGE. =====
Two defects were found underneath every content in this block and fixed together. Full derivation
and measurement: research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/SPEC.md §4x.

(1) THE I-O BRIDGE DID NOT CLOSE. data/build_io_bridge.m combined an INDUSTRY x INDUSTRY,
    domestic-only Leontief inverse (Table 7, direct allocation of imports) with a PRODUCT-axis,
    imports-INCLUSIVE final-demand vector (Table 2), and formed V_hat as industry VA over PRODUCT
    total use. sum(B*f)/GVA came to 1.020185 and the PRODUCT-LEVEL miss was 9.29% of gross output.
    The ABS data were never at fault: Table 7 reproduces inv(I-A) rebuilt from Table 5's own flows
    to 1.19e-06. The builder now uses Table 5 for the numerator and Table 5 + Table 3 for the
    denominator, closes to 6e-09 product-by-product, and ASSERTS it (it used to print a failing
    check). It also matches Table 17's independently-published primary-input content to 3.6e-06.

(2) ⚠ THE LEG CARVE, which was the LARGER half (the basis error was only ~0.55pp of a ~10pp gap).
    m_ib was the market VA content of ALL GFCF, and this file applied it to w_ib AND to w_gi while
    routing w_ih separately at m_ih_io -- so the residential-building and general-government
    dollars were valued at the wrong content twice over. m_ib now carries the BUSINESS-GFCF
    content (total GFCF ex-residential-building ex-general-government; io_bridge m_ibx) and the
    gi legs get their own m_gi / n_gi. {ibx, ih, gi} partition GFCF exactly.

WHAT THAT BUYS: at the model's own weights the raw closure base is now 0.580651 against the I-O's
OWN nominal market-ex-ag VA share of 0.580455 -- agreement to +0.03%. The entire residual s_m
carries is the NOMINAL-vs-CHAIN-VOLUME basis of the target itself (0.580455 vs the 0.583000 pin,
-0.44%). Nothing is left for the contents to absorb. build_io_bridge.m now also asserts the
partition identity Sum_k share_k*content_k == the sector's VA share, which is the check that would
have caught the ib double-count at birth (it misses by ~4e-3, six orders above its 1e-8 tolerance).
```

## m_ih

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1782</sub>

```text
(ex-residential-building, ex-general-government), NOT all GFCF as before
— see (2) above. phi_mcapex_dom rescales via :~1721; mining capex IS
business investment so it reads the right bundle.
===== STAGE K (2026-08-04): dwelling investment now has its OWN I-O content. =====
m_ih/n_ih were := m_ib/n_ib on the stated ground "ABS 5209 GFCF not asset-split", and the w_iad
audit records an AU ih content as GENUINELY UNOBTAINABLE IN-REPO. That objection is about the
INSTITUTIONAL axis and on that axis it is CORRECT: io_tables_australia.xlsx Table 2 has exactly
three GFCF columns and they are private / public corporations / general government (measured
totals 457042.0 / 41224.2 / 108041.9 AUD m), so dwellings cannot be separated from other private
GFCF that way. Nothing here disputes that.
THE PRODUCT AXIS IS NOT BLOCKED, and it was already in the table. IOIG 3001 is "Residential
building construction" -- one product row -- so the dwelling-investment bundle carves out with
the identical zero-the-other-rows construction fX_res/fX_ag already use, with NO new data. Same
discharge as the Stage I export blocker (SPEC.md §4s). data/build_io_bridge.m now emits the rows
(m_ih_io/n_ih_io/leak_ih_io) so this is a TRACKED, REGENERABLE coefficient, not a calibration --
which is what makes the audit's reason 3 fall for this leg rather than be worked around.
WHAT IT SAYS, and it is the opposite of what the identity census wanted: residential building is
MORE domestic and LESS import-intensive than the economy-wide capital-goods bundle --
market VA 0.763880 vs 0.622790 (business GFCF), import+tax leak 0.193633 vs 0.323403. So the
census's apparent "ih needs 0.3227 of import content and has 0.1480" was an ARTEFACT of routing
housing investment at the wrong VA content. The real requirement is 1 - m_ih - n_ih = 0.2154.
⚠ STAGE K IS NOT EXPOSED TO THE BRIDGE DEFECT, contrary to the caveat recorded on 2026-08-04.
The worry was that IOIG 3001 was one of the worst rows in the failing product-level closure
(+28.9%). On the corrected basis m_ih_io moves only 0.758228 -> 0.763880, +0.7%: the row error
was in the RECONSTRUCTION, not in the coefficient. What did move is s_ih_val (0.203435 ->
0.158386), a product->industry axis change on a REPORTING row that nothing routes.
SCOPE: this is new residential building as a PRODUCT. Alterations & additions are the same
product and so are covered; OWNERSHIP TRANSFER COSTS are not, and au_pac.mod carves those out
separately in any case (a_to_stamp / OTC).
```

## m_gi

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1813</sub>

```text
PHASE 1: the gi leg no longer borrows m_ib. General-government GFCF is COL_I(3) of the I-O use
table -- its own institutional column -- so it has a directly measured content and needs no
stand-in. It is MORE market-intensive than business GFCF (0.683861 vs 0.622790) and less
import-intensive (leak 0.273170 vs 0.323403).
```

## s_div_cst

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1820</sub>

```text
Option 0a DIVISION SATELLITE rows (report-only; build_io_division_rows.m, ABS 5209 2021-22 IxI; see
research/blocks/industry/IO_LINKAGES_SCOPING_2026-07-23.md). Divisions partition market-ex-ag: cst = construction
(IOIG 3001-3201), gds = goods-producing ex construction (manufacturing 1101-2502 + utilities 2601-2901),
svc = market services (rest, incl 6702 real-estate services). The svc row and s_div_svc are EXACT
residuals of the pinned m_k bridge scalars / of 1, so the three divisions sum to the live aggregate to
machine precision (trap var yhat_sat_sum_rep verifies == 0). o_d_ih := o_d_ib (ABS 5209 GFCF columns are
not asset-split; same convention as the aggregate m_ih := m_ib -- construction content of housing
investment is therefore understated in cst, overstated in svc).
```

## o_cst_c

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1831</sub>

```text
PHASE 1: scaled to PRESERVE THEIR SHARE OF m_k, since m_c/m_ib/m_g/m_x all moved. Exact for
c/g/x, where only the basis scalar changed. ⚠ APPROXIMATE for ib: the bundle itself changed
(all GFCF -> business GFCF ex-residential ex-govt), so the construction and goods shares of the
ib column are now applied to a slightly different basket. Disclosed rather than hidden --
re-deriving them properly needs a division carve of the three GFCF slices in
build_io_division_rows.m, which is owed. o_svc_* remain exact residuals either way, so check (c)
holds regardless and the aggregate m_k this satellite reports against is unaffected.
```

## beta_cost_imp

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1844</sub>

```text
A1 INTERMEDIATE-COST PASS-THROUGH (candidate channel, DEFAULT OFF theta_cost=0 -> bit-identical).
I-O linkages scoping 2026-07-23 pre-test (i): external intermediate inputs of the market-ex-ag sector
(ABS 5209 2021-22 IxI) = 18.5% of gross output (imports 14.2%, mining 2.1%, elec/gas 1.4%, petroleum
products 0.9%) = 50.5% of market VA -- MATERIAL, and stable across vintages (2018-19: 18.0%).
pcost_nm_rel = external-input cost RELATIVE to the own VA price (stationary, SS=0), weights = the two
model-priced sources normalized (imports 0.1423, mining 0.0208 of GO; elec/gas+petrol have no model
price -- excluded, documented limitation). The EC leg theta_cost*pcost_nm_rel(-1) in pQ_level_nm mirrors
the theta_rer*(pcm_aud_level-pQ_level_nm_cyc) level-EC pattern (I(1)-safe: same de-drifted level infra).
Belief seam: pcost_nm_rel is NOT a companion state; belief reads piQ_hat + gaps (:2029 doctrine) => no
h_pac regen while calibrated (Tier-3 falsified 2026-07-23). PROMOTION was put to the data 2026-07-23
(estimate_theta_cost_ecm.m, marginal EC-leg design mirroring estimate_va_price_rer_ecm.m): headline
theta=+0.0215 HAC t=1.80 (short of 5%), and on the ESTIMATION window 1993Q2+ theta=+0.0038 t=0.24 --
the full-sample near-significance is pre-inflation-targeting. VERDICT: theta_cost STAYS 0 (structurally
present, empirically dormant; consistent with theta_rer=0.0067 and the E1 relative-price precedent).
DON'T re-chase without new data or a pre-1993 regime question. If ever calibrated anyway (e.g. for
energy/carbon scenarios): theta <= 0.01 (the 0.02 diagnostic already doubles FX->wage pass-through),
then the full artifacts/RDP re-pin batch. Full pass-through scale: 0.23*b0_pQ ~ 0.059.
```

## b_g_gap

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 1862</sub>

```text
E4 (2026-07-03): fiscal belief state, SHARED eps_g with the live fiscal shock -> fiscal shocks now UPDATE BELIEFS (closes the Table 3.1b blindness: bond-market repricing + wage-slack response under fiscal scenarios)
```

## b_i_gap

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 1881</sub>

```text
ESAT-BVAR 2026-07-03: CONTEMPORANEOUS b_u_gap (triangular A0 -- see beta_u_belief comment) + own alpha_i_belief (was borrowing live alpha_i). 100* = EXPLICIT fraction->percent bridge (beta_u_belief native 0.099 -- B13 Phase 1 2026-07-25, algebraic identity).
```

## rho_pcomgap

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1881</sub>

```text
commodity channel runs ONLY through investment -> capacity -> output).
T4 GUARD (2026-07-04 industry-PAC audit): the belief law b_q_m_gap loads psi_qm on
dln_pcom(-1) while the live q_m_gap loads it on pcom_gap -- a growth-vs-gap mismatch that
is inert ONLY because psi_qm = 0. If psi_qm is ever re-estimated non-zero, ALIGN the two
regressors first (else beliefs and realizations diverge silently).
```

## b_u_gap

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 1890</sub>

```text
ESAT-BVAR 2026-07-03: CONTEMPORANEOUS gap combination (triangular A0; was lagged). F2 2026-07-04: EMPLOYMENT-relevance weights (see w_okun_* block) -- dwellings dropped (no live employment leg), ag excluded (no belief state)
```

## w_x_res

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1918</sub>

```text
===== REVERTED TO 1.0 ON 2026-08-05 (review of the 2026-08-04 session). =====
It was set to the identity-restricted 1.2235 on 2026-08-04. That is withdrawn.
THE REASON IS THE FILE'S OWN RULING, WHICH THE VALUE CONTRADICTED. The two
notes below -- this parameter's own derivation note and the Stage G rationale
at chi_xsup -- both state that eta_xm is "deliberately LEFT AT 1.0" and that
imposing the identity value "would make resource export volumes over-respond to
mining output by ~19% as a behavioural matter, which no estimate here supports".
The code then imposed it anyway and the two notes were left standing, so the
compiled model contradicted its own documentation in two places.
IT IS ALSO INCONSISTENT WITH HOW AGRICULTURE WAS TREATED THE SAME DAY. At
eta_xag (:~2400) the identity value 4.19 is explicitly REFUSED, with the residual
"MEASURED AND REPORTED rather than closed by an elasticity nothing supports".
The identical argument applies here; the mining number was merely small enough
to look harmless. Two supply sectors must not be adjudicated by different rules.
WHAT THE IMPOSED VALUE ACTUALLY ASSERTED. eta_xm > 1 says resource export VOLUME
rises MORE than the mining output volume that produced it -- i.e. domestic mining
absorption FALLS when mining output rises. The restriction exceeds 1 only because
mining VA is 0.1180 of GDP while resource exports carry only
w_x*w_x_res*mn_xres = 0.25*0.515788*0.735062 = 0.0948 of it: the ~19.7% gap is
mining VA sold DOMESTICALLY (feedstock, refining, domestic gas). Setting eta_xm =
1.2235 made that 19.7% disappear by assumption rather than routing it.
WHERE THE 19.7% GOES NOW: Stage O (chi_ivm, :~2098) gives it a MINING INVENTORY
position, the exact mirror of Stage M's farm inventory and the same construction
PEER-A uses (A15A "Mining Inventories KSMIN", driven by mining output growth).
That is an accounting statement, not an elasticity, so it is admissible where
this was not. eps_q_m's closure is therefore NOT given up by this revert.
⚠ THE "NUMERICALLY INERT" NOTE THAT STOOD HERE IS RETIRED -- it was true
only while the export content split was disabled. As of 2026-08-04 eta_xm
is live TWICE OVER: (i) the split landed (m_xres = 0.176129566508), so the
content-correction coefficient it multiplies is nonzero; (ii) Stage G
(chi_xsup) puts it directly in the dln_x supply push, where it is a
genuine BEHAVIOURAL elasticity -- how much export volume a unit of mining
output volume delivers. It is deliberately LEFT AT 1.0: one-for-one in
VOLUME is the natural statement (the extra tonnes are shipped) and nothing
in the repo supports more. The identity-closing value is larger, for the
units reason set out below, and is NOT imposed.
---- RE-DERIVED 2026-08-04, as the handoff instructed. Findings: ----
The identity restriction is eta_xm = w_qn_m/(w_x*w_x_res*mn_xres). It
reproduces 1.19 ONLY on one specific basis pairing (chain-volume w_qn_m
= 0.1180 with mn_xres basis-rescaled by s_mn = 1.0306). Across the four
defensible pairings of {chain-volume, nominal} w_qn_m x {raw, rescaled}
mn_xres the answer spans 1.176 - 1.227. So 1.19 is a ~+-2% BAND, not a
sharp number, and should never be quoted to 3 significant figures.
⚠ A THIRD, INDEPENDENTLY-BUILT VALUE EXISTS AND DISAGREES: data/
io_bridge_coefficients.csv carries eta_xm = 1.129398, built by
build_io_bridge.m:110 as mining_exports/mining_va_direct. It is a
DIFFERENT OBJECT -- a level ratio X_res/VA_m, not VA_m/(X_res*mn_xres) --
so the two are not alternative estimates of one quantity and must not be
averaged or cross-checked against each other. Nothing reads the CSV value;
the .mod literal is the only live one.
⚠ AND THE RESTRICTION IS NOT A BEHAVIOURAL ELASTICITY. It exceeds 1 only
because mn_xres < 1 (a resource-export dollar embodies ~75% mining VA, the
rest being other sectors' inputs), so closing the accounting needs a
LARGER export move per unit of mining VA. Imposing it would make resource
export volumes over-respond to mining output by ~19% as a behavioural
matter, which no estimate here supports. Per the coefficient policy
(impose theory targets, estimate speeds, calibrate only where
unidentified) this is an identity-closure device, not a target, and it
must be adjudicated alongside the split rather than imposed with it.
1.0 leaves ~16% of the mining leg unmatched; that is the honest cost.
⚠ 2026-08-05: that last sentence is superseded in the good direction. The
unmatched share is exactly 1 - w_x*w_x_res*mn_xres/w_qn_m = 19.7%, and it is
no longer a cost -- Stage O routes it to mining inventories. The gap is a
DISPOSITION fact (mining VA not exported), not an elasticity shortfall, and
it is now stated as one.
```

## ln_c_level

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 1919</sub>

```text
DSR WIRING (2026-07-03, deep-review M1): mortgage debt-service (alpha_DSR<0) + deposit interest-income offset (alpha_dep>0) cash-flow legs MOVED here from the reporting-only dln_c_star_bar -- the paper's advertised live mortgage cash-flow channel now actually reaches live consumption. /100 = pp->fraction bridge; both gaps stationary SS=0 (BK-safe).
```

<sub>from `au_pac.mod` block comment, pre-split line 3259</sub>

```text
GROWTH-NEUTRALITY FIX (2026-07-03, deep-review M3): the h-vector's c_hat-lag loading is evaluated NET of the
persistent potential-output anchor (ln_QN_cyc - ln_QN_g), exactly as the mining PAC (:~2087) nets its target
to a cyclical proxy. c_hat's LR elasticity to the anchor is a_c_y/(1-rho_c_aux) = 0.419/0.419 = 1, so under a
PERMANENT supply shift the netted term -> 0 at the new SS and ln_c_level = c_hat exactly (unit permanent-income
elasticity restored). Pre-fix the frozen +0.0393*c_hat(-1) forced ln_c_level = (1+0.0393/b0_c)*c_hat = 1.216*c_hat
(+22% permanent consumption overshoot) -- the same disease fixed for ib (:~1900) and ih (:~1842). Bit-identical for
all shocks that leave potential untouched; near-identical for monetary (transitory capital dip in ln_QN_cyc, O(h*0.05%)).
REGIME=1 (MCE) was already immune (recursion loads diff(c_hat) -> 0 at SS).
```

## ln_ib_level

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 1928</sub>

```text
Tier-3 (2026-07-03): ln_ib_m_cyc is the de-drifted companion of ln_ib_m_level (identical in the detrended system) -- the stationary composite no longer blends in a declared-trending var, so it does not depend on the disabled BGP test to parse correctly
```

## chi_mcapex

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 1987</sub>

```text
Stage J multiplies it by (1-chi_mcapex) in both phi_mcapex_dom and om_iad_ibm,
so it is now the DISABLE-PATH value only. Kept, not deleted, because it is what
chi_mcapex = 0 restores. Its provenance was never mining-specific -- C4's note
cites it as "I-O investment import content ~0.16-0.18" -- and it sits BELOW the
capital-goods bundle's own leak_ib = 0.288660, which is what made the C4
construction a double deduction. See the phi_mcapex_dom note below.
C4 (2026-07-11, mining-capex domestic-content spillover; audit Finding 4): the dln_Q_nm_dem investment leg
(:3146) previously subtracted w_ib_m*dln_ib_m WHOLESALE, netting mining capex's non-mining-market demand
contribution to exactly zero (only the import leg omega_m_imp*w_ib_m*dln_ib_m in `iad` survived). The 115-product
I-O table (io_tables_australia.xlsx, via build_io_bridge.m) has NO purchasing-industry axis for GFCF -- Table 2's
three GFCF columns are by PRODUCT TYPE aggregated across ALL investing sectors, so there is no literal
"mining-GFCF column" to extract; build_io_bridge.m's m_ib (=0.670678, market-ex-ag VA content per $ of the
ECONOMY-WIDE capital-goods bundle) is the best available I-O routing coefficient and is already used for every
other investment leg in dln_Q_nm_dem. phi_mcapex_dom = (1-omega_m_imp)*m_ib reuses that SAME coefficient, scaled
down by mining's own (already-pinned, I-O-sourced) import-content share, so mining capex is treated as an
average-basket investment dollar MINUS its documented extra import leakage -- conservative by construction
(phi_mcapex_dom < m_ib, so the domestic-content add-back at :3146 is strictly smaller than the subtraction it
partially offsets; net mining leakage into `iad` stays exactly omega_m_imp, unchanged). NB the sign nets out
POSITIVE because dln_ib itself mechanically CONTAINS w_ib_m*dln_ib_m via the aggregation identity
ln_ib_level = w_ib_nm*ln_ib_level_nm + w_ib_m*ln_ib_m_cyc (with diff(ln_ib_m_cyc) == dln_ib_m exactly): the
pre-existing -w_ib*m_ib*w_ib_m*dln_ib_m subtraction exactly cancels that embedded term, so the net mining-capex
coefficient in dln_Q_nm_dem is +w_ib*phi_mcapex_dom*w_ib_m >= 0 -- no double-count. Gated live by this
parameter (=0 restores the pre-C4 zero-multiplier behavior bit-identically); see research/blocks/investment/MCAPEX_SPILLOVER_C4_NOTE.md
for the 2003-2012 historical-decomposition test that set the default below.
===== STAGE J (2026-08-04): the C4 construction DOUBLE-DEDUCTS IMPORTS. =====
Measured, not asserted. AT chi_mcapex = 0 (the pre-Stage-J model, which these figures describe)
a $ of mining capex routed phi_mcapex_dom = 0.5459 of market VA, ZERO non-market VA
(dln_Q_nmk_dem stripped w_ib_m*dln_ib_m and never added it back, and iad_e had no mining-capex
slot at all), and 0.1633 of imports -- 0.7092 in total, leaving 0.2908 per dollar uncovered
against 0.0596 for every other investment dollar. That 4.9x gap WAS eps_ib_m's 58%
identity error: at impact the whole sd_gap is mining capex's, and 0.0612pp/0.2104pp = 0.2909
reproduces the parameter algebra exactly (research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/SPEC.md §4u).
WHY IT DOUBLE-DEDUCTS: m_ib is VA content per $ of the capital-goods bundle and ALREADY nets that
bundle's own import content (1-m_ib-n_ib = 0.3227; io_bridge's own leak_ib = 0.288660). Multiplying
by (1-omega_m_imp) removes another 17.4% of the SAME leakage. The C4 note's stated rationale --
"an average investment dollar MINUS its documented extra import leakage" -- also has the sign
backwards: omega_m_imp = 0.174 is BELOW the bundle's own leakage, not above it, so it is not an
extra leak at all. C4's own §3/§10 flagged exactly this tension (leak_I = 0.288660 vs 0.174,
"counter-intuitive... worth a dedicated look") and deliberately did not act on it.
WHAT chi_mcapex = 1 DOES: routes mining capex exactly as the economy-wide capital-goods bundle on
BOTH sides -- m_ib/n_ib on the VA side, mu_iad_ib/mu_iad_e_ib on the import side. That is the only
statement the data supports: C4 §2 established by direct inspection that io_tables_australia.xlsx
has NO mining-GFCF-by-product cell, so there is no in-repo basis for ANY mining-specific content.
C4 applied that finding to one side only and kept a mining-specific number on the other; this
applies it consistently. Both carve-outs then become algebraic no-ops.
NOT FREE: Check H (a)/(b) pin Sum_j w_j*m_j == w_qn_nm, so raising mining capex's routing forces
the closure scalars s_m/s_n to be re-derived and every other content down ~0.54%/0.65%. That
reallocation is measured on the census, not assumed -- see the sweep record in SPEC.md §4u.
```

## i_gap

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2048</sub>

```text
B1 full-swap: live Taylor activity leg on the UNEMPLOYMENT gap (MARTIN), not the output gap. alpha_i_live = alpha_i (STRONG_TAYLOR -> 1.04). 100* = EXPLICIT fraction->percent bridge (u_gap 0.01=1pp; beta_u native 0.644 -- B13 Phase 1 2026-07-25, algebraic identity).
```

## chi_ivag

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2070</sub>

```text
===== STAGE M (2026-08-04): the farm inventory position. =====
THE PROBLEM. eps_ag/eps_y_ag were the only two shocks above 50% on the identity census, and the
wedge peaks at h=0 (-0.1084 pp against yhat_au +0.1216). Farm VA hits GDP-P at IMPACT; nothing on
GDP-E moves at impact, because the model has no farm-output -> demand channel at all (pi_au_food
carries no farm term, and ln_x_eq's w_x_ag is an export TARGET weight, not a flow). A price ->
real-income -> consumption channel operates over quarters and CANNOT close an impact wedge --
that route was proposed in an earlier handoff and is REFUTED by the timing (SPEC.md §4w(iv)).

THE MECHANISM, and it is an ACCOUNTING STATEMENT rather than an elasticity -- the same character
as Stage H, which is why it is admissible where an elasticity would not be. An unsold harvest IS
inventory accumulation in the same period.

⚠ WHY IT CANNOT BE DONE THROUGH iv_gap. iv_gap enters ln_Q (:~3612) AND ln_Q_div/ln_Q_E/yhat_dom
IDENTICALLY, so it cancels out of sd_gap = ln_Q_E - ln_Q exactly and can absorb nothing. That is
correct as it stands, and is NOT the defect: under the model's sales/demand reading of the market
VA aggregate (yhat_nm_dem error-corrects to potential), `+ iv_gap` in ln_Q is the sales -> output
conversion and belongs there. The real mismatch is that ln_Q_ag is a PRODUCTION object while
yhat_nm_dem is a DEMAND object, and the identity mixes the two.

SO: iv_ag enters the EXPENDITURE aggregates ONLY. That is not an asymmetry bolted on to make a
number work -- the unsold harvest is ALREADY inside ln_Q, via w_qn_ag*ln_Q_ag, because farm VA is
measured on production. Adding it to the expenditure side is what makes the two sides agree; it
would be a DOUBLE COUNT to add it to ln_Q as well.

FORM: the RESIDUAL disposition of the farm gap -- what the harvest gap moved, LESS what the farm
export door already took. The expenditure side picks up precisely the farm gap term the production
side carries, at every horizon, and reverts with it (yhat_ag_gap is mean-reverting, so no permanent
inventory level results). No new dynamics, no new speed parameter, nothing estimated.

⚠⚠ NETTED 2026-08-05, AND IT WAS DOUBLE-COUNTING BEFORE. As originally written this was
    iv_ag == chi_ivag*w_qn_ag*yhat_ag_gap
i.e. 100%% of the harvest booked as unsold. The paragraph below justified that on the ground that
"the model has no farm -> demand channel: there is no other leg for it to show up in". THAT WAS
ALREADY FALSE WHEN IT WAS WRITTEN: Stage I (chi_xag, :~2455) had landed 48 minutes earlier in the
same session and put a farm-export leg into dln_x reading the SAME yhat_ag_gap. So the expenditure
side booked the harvest twice, exactly as this note's own warning said it must not.
MEASURED, from the committed census (diagnostics/sd_gap_irf_decomp_report.txt, eps_ag, h=0):
    GDP-P  agriculture  +0.1247    (= w_qn_ag*yhat_ag_gap, the whole harvest)
    GDP-E  iv_ag        +0.1247    100%% of it, as inventories
    GDP-E  w_x*ln_x     +0.0593    another 47.6%% of it, as exports
and that +0.0593 is entirely this leg: 0.25*0.040509*5.854 reproduces it exactly. The residual then
survives as "G1 uncovered content" +0.0315 and an import drag -0.0167 -- for a farm export dollar
that is ~49%% AGRICULTURE VA which had already moved. It was booked as uncovered content because
nothing netted it.
THE NETTED FORM. Per unit of yhat_ag_gap the farm export door removes w_x*w_x_ag_val*eta_xag
dollars of gross exports, of which ag_xag_c is AGRICULTURE VA -- the only part that mirrors the ag
VA move (the market and non-market content of a farm export dollar is separately mirrored in
dln_Q_nm_dem / dln_Q_nmk_dem, and the import content on the expenditure side). So
    iv_ag = chi_ivag*(w_qn_ag - chi_xag*eta_xag*w_x*w_x_ag_val*ag_xag_c)*yhat_ag_gap
          = (0.021300 - 0.004957)*yhat_ag_gap = 0.016343*yhat_ag_gap
i.e. an EFFECTIVE unsold share of 76.7%%, down from 100%%.
TWO INDEPENDENT ROUTES AGREE, which is the check that this is a measurement and not a fudge:
commit 47d18d34's probe_ag_disposition.m measured DIRECT farm-product exports at 23.4%% of all
agriculture VA, giving an unsold share of 76.6%%. The derivation above gives 76.7%%. They share no
arithmetic (one is an I-O disposition census, the other the model's own export-leg coefficients)
and they agree to 0.13pp.

⚠⚠ MEASURED OUTCOME, AND IT DOES NOT LAND AT ZERO -- READ THIS BEFORE TOUCHING ag_xag_c.
eps_ag's expenditure over-response goes  +11.8%% -> -11.4%%: the double count is removed and an
UNDER-response of almost identical magnitude appears. That is not the netting being wrong. It is
the netting revealing a SECOND defect that the double count was cancelling, and the arithmetic
identifies it exactly. At h=0, for the identity to close, iv_ag must give up only what the export
leg leaves UNMATCHED, which is
    X * (1 - m_xag - n_xag - imp_xag)     where X = gross farm exports = 0.0593pp
With the I-O's own farm-export import content leak_xag = 0.164257 that bracket is 0.496 ~ ag_xag
and the netting above is exactly right. But the iad twins have no q_iad_xag: farm exports ride
the NON-RESOURCE marginal rate q_iad_xnr = 1.705474, an implied import content of ~0.412 rather
than 0.164. The bracket becomes 0.249, the required netting is 11.9%% of the farm VA move rather
than 23.3%%, and the difference -- 0.0142pp, or 0.239 per export dollar against F7's measured
over-charge of 0.412-0.164 = 0.248 -- IS the residual, to within 0.01.
KEPT ANYWAY, on the register's own Phase 1 ruling: "reverting would mean restoring a measurably
wrong construction to make a metric look better, which is the theta_E error one level up." The
pre-netting state was two structural errors partly cancelling -- the exact failure mode the
:1953 audit condemns. The post-netting state is one structural error, named, quantified, and
isolated to a leg that is now the binding item. ⚠ REVERT IS ONE LITERAL: ag_xag_c = 0.

⚠ WHY F7 IS NOT FIXED HERE, and it is deeper than "not enough time". q_iad_* is an
average-preserving RATIO set calibrated from per-leg "need" = the content imports must absorb =
1 - (routed VA). For farm exports that need is 0.663 when agriculture VA is UNROUTED (a demand
shock, eps_x / eps_wdr: ln_Q_ag is exogenous and does not respond) but ~0.164 when it IS routed
(a supply shock, eps_ag / eps_y_ag: Stages M and N give the ag content a counterpart). A SINGLE
q_iad_xag cannot express both. So this is not a missing literal -- it is the point where the
"unrouted VA behaves like imports" calibration premise breaks down, and Stages M/N are what broke
it. That is a design decision for the principal, not a defect fix, and it must not ride inside
a correction pass. RECORDED at the iad equation (:~4437) as the binding open item.
⚠ SCOPE, disclosed. This nets the DIRECT push only. ln_x_eq also carries w_x_ag*ln_Q_ag, so farm
output reaches exports a second time through the export ECM, slowly (b0_x). That route contributes
nothing at h=0, which is where the wedge peaks and where this fix bites, so netting the push is
exact at impact and an under-net thereafter. Removing the double ROUTE is Stage N's own owed item
("the ln_x_eq export EC interacting with the capacity jump, NOT isolated, and owed") and is a
separate structural decision -- mining does not have it, because ln_x_eq carries mining CAPACITY
ln_QN_m while the push carries only the gap. Recorded, not actioned here.
⚠ STILL OPEN, and unchanged by this: the processed-food export route (17.0%% of ag VA, running
through xoth at market content) and DOMESTIC food absorption (43.7%%, no channel at all). Those are
absorbed by iv_ag as inventories today, which is the honest placeholder -- they are genuinely
unsold in a model with no channel for them -- but they are NOT inventories in the data.
DISABLE SWITCH: chi_ivag = 0 makes iv_ag identically zero and every term it enters vanishes
bitwise -- the pre-Stage-M model, exactly. Setting ag_xag_c = 0 recovers the pre-netting
(2026-08-04) form exactly, for attribution.
```

## cf_ibm_gap

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2146</sub>

```text
P2 (2026-06-25): mining cash flow reads the OBSERVED price LEVEL (= pcom_bar + pcom_gap) -> responds to BOTH the permanent trend AND the transitory cycle. Bit-identical for transitory shocks (pcom_level==pcom_gap when pcom_bar==0); a permanent ToT now drives mining capex/capacity.
```

## ib_m_hat

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2148</sub>

```text
MINING-BALANCED-GROWTH (#2 Config A, 2026-06-24): + ln_Leff_cyc = desired mining capital scales with the effective labour-supply input, so capital DEEPENS with pop/NAIRU/participation/hours/lambdaN -> K/L constant (was capital commodity-only -> K/L fell). ln_Leff_cyc=0 ex-supply-shock => commodity/monetary IRF BIT-IDENTICAL.
```

## pac_expectation_pac_ib_m

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2157</sub>

```text
GROWTH-NEUTRALITY FIX (2026-06-25): the target-lag loading acts on the CYCLICAL part of ib_m_hat (= theta_ibm_cf*(1-s_rent_m)*pcom_gap/100, what the belief was minted on), NOT the full ib_m_hat -> the PERSISTENT legs (pcom_bar, ln_Leff_cyc) get 0 PAC -> no permanent overshoot. Bit-identical for transitory shocks (ib_m_hat == this proxy when pcom_bar==ln_Leff_cyc==0).
```

## ag_xag_c

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2170</sub>

```text
AGRICULTURE VA content per $ of FARM exports, io_bridge five-sector partition (data/
io_bridge_coefficients.csv, ag_xag). Deliberately RAW, not closure-rescaled by s_m/s_n: agriculture
is an UNROUTED sector, so this content appears in no closure sum and Check H (a)/(b) neither
constrain it nor are touched by it -- the m_xnr precedent at :~1935. It is the share of a farm
export dollar that mirrors agriculture VA, and it is what iv_ag must net.
```

## chi_ivm

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2176</sub>

```text
===== STAGE O (2026-08-05): the MINING inventory position -- the exact mirror of Stage M. =====
WHY IT EXISTS. Reverting eta_xm to 1.0 (:~1914) restores the volume-neutral reading of the
resource-export supply push, and with it the disposition gap that the imposed 1.2235 had hidden:
    mining VA moved per unit of q_m_gap ................... w_qn_m               = 0.118000
    taken by the export door (its MINING VA content) ...... w_x*w_x_res*mn_xres_c = 0.094784
    residual, i.e. mining output produced and not exported  ...................... = 0.023216
That 19.7%% is mining VA sold DOMESTICALLY -- coal and gas to electricity generation, refinery
feedstock, construction materials. The model has no domestic intermediate-use channel for it, so
under a mining supply surprise it has nowhere to appear on the expenditure side at all. That was
the whole of eps_q_m's 41.7%% residual, and imposing eta_xm > 1 "closed" it by asserting that
domestic mining absorption FALLS when mining output rises, which is not credible and which the
eta_xm note itself says no estimate supports.

THE MECHANISM IS THE STAGE M ARGUMENT, VERBATIM, WITH MINING FOR AGRICULTURE. ln_Q_m is a
PRODUCTION object (ln_Q_m == ln_QN_m + q_m_gap, a supply AR around capacity) while the expenditure
aggregates are sales objects. Output produced and not sold in the same quarter IS inventory
accumulation. It is an ACCOUNTING statement, not an elasticity, which is why it is admissible here
where eta_xm = 1.2235 was not -- the same distinction SPEC.md §4j pre-registered for Stage G.
PRECEDENT: PEER-A carries this explicitly as "A15A: Mining Inventories (KSMIN)", an inventory
equation loading on mining output growth (a2ksmin*{log(egmin/egmin(-1))-gr}), alongside its farm
twin A14A KSFM. AUSPAC now has both. PEER-B reaches the same place structurally, with gva_min
supply-determined and mapped into demand through its own I-O coefficient d_min = gva_min/in_vmin.

EXPENDITURE SIDE ONLY, for the Stage M reason: the unsold tonnage is ALREADY inside ln_Q via
w_qn_m*ln_Q_m, because mining VA is measured on production. Adding it to ln_Q as well would double
count. RESIDUAL BY CONSTRUCTION, for the reason Stage M got wrong and this does not: the export
door is netted inside the coefficient, so the two legs cannot both book the same tonne.

GAP ONLY, NOT CAPACITY -- and this is a deliberate limit, not an oversight. iv_m reads q_m_gap,
which is stationary, so the stock reverts and no permanent inventory level results. A PERMANENT
mining capacity rise (eps_y_m -> ln_QN_m) leaves the same 19.7%% shortfall and CANNOT be routed
here: routing a permanent flow to inventories makes stocks grow without bound, which is exactly
the argument commit a67e14b9 used to leave eps_y_ag out of Stage M. The permanent margin needs a
genuine domestic-absorption channel (mining -> intermediate use), which does not exist in this
model. OWED, and now quantified rather than implicit.

DISABLE SWITCH: chi_ivm = 0 makes iv_m identically zero and every term it enters vanishes bitwise
-- the pre-Stage-O model, exactly.
```

## + w_ttb15*dln_k_m(-15) + w_ttb16*dln_k_m

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2181</sub>

```text
BGP: +g_y. MINING-BALANCED-GROWTH (#2 Config A, 2026-06-24): proper CRS -> effective-labour leg at the LABOUR SHARE (1-kappa_qk_m)=0.49, not 1 (was over-weighted, which scaled output +1 with NO capital deepening). Now capital (kappa_qk_m, deepens via ib_m_hat+ln_Leff_cyc) + labour (1-kappa_qk_m) both +1 -> output +1, K/L constant. Pairs with ln_QN_m.
```

## dln_y_star_nm

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2187</sub>

```text
+kappa_xq export-capacity. NAIRU-IN-LABOUR-SUPPLY (2026-06-24): NAIRU now enters the labour input as (1-alpha_nm)*dln_emprate (the (1-u*) leg), REPLACING the additive -kappa_unm*Delta(u_star_gap)/100 shifter -> the CES gives the same labour-share impact PLUS capital deepening (1:1 LR) PLUS the employment response (kappa_unm now unused). Pairs with ln_QN_nm via ln_N_eff.
```

<sub>from `au_pac.mod` block comment, pre-split line 3646</sub>

```text
lambdaN-FIX (2026-06-23): labour input = EXOGENOUS population trend dln_pop_bar, NOT the output-inverted employment
trend (dln_n_star_bar - Delta yhat_nonfarm). The two are algebraically identical EXCEPT dln_n_star_bar embeds
-dln_lambdaN/(1-alpha_k) (productivity backed out of OUTPUT; historical formula -- alpha_k=0.45, param pruned 2026-07-25 D25-S2); feeding that into the potential CES made a lambdaN rise
SHRINK the labour input -> potential responded WRONG-SIGNED (-0.27, should be +1). dln_lambdaN==0 for every non-lambdaN
shock, so this is BIT-IDENTICAL except eps_lambdaN_LR, which it corrects to +1. (dln_n_star_bar stays the trend
EMPLOYMENT object for the labour block ln_N_star, where the output-inversion is correct.)
OVERSHOOT-FIX (2026-06-23): NO cyclical-capital term (dropped alpha_nm*dln_k_nm). dln_k_nm is the ACTUAL,
cyclical-investment-driven capital; feeding it into potential let a lambdaN-induced investment boom deepen
capital and amplify potential to 1/(1-alpha)=1.54 (Solow), an OVERSHOOT for a gap-model trend. Potential
capital is now the deterministic trend (ln_pot_trend, used in the level form ln_QN_nm), so lambdaN -> potential = +1
EXACTLY. Makes potential cleanly supply-side (invariant to cyclical investment). Deterministic g_y capital growth
stays in g_qnm. (Cyclical capital still drives ACTUAL output via the gap, not potential.)
PEER-B-ARCH (2026-06-23): LABOUR-AUGMENTING lambdaN + ACTUAL capital. dln_lambdaN augments effective labour: (1-alpha_nm)*(dln_pop_bar+dln_lambdaN),
NOT a Hicks-additive +dln_lambdaN. With ACTUAL capital (alpha_nm*dln_k_nm restored) labour-augmenting lambdaN -> output 1:1 in the LR (BGP Y prop A*N),
whereas Hicks+capital-deepening -> 1/(1-alpha)=1.54 (the overshoot). Keeps capital channel in potential for other shocks (un-does the frozen-trend side-effect on the monetary gap). PEER-B file 8: gva_trend uses actual capital x trend utilisation + labour-aug lambdaN.
PEER-B-ARCH: LABOUR-AUGMENTING lambdaN + ACTUAL capital (alpha_nm*dln_k_nm). Labour-aug -> output 1:1 in the LR IF capital
restores K/Y; residual overshoot (~1.07) = capital over-accumulating (under investigation). Keeps the capital channel in potential (monetary gap = B1 -0.49).
```

## dln_y_star_dw

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2199</sub>

```text
PEER-B-ARCH: dwellings potential = ACTUAL dwelling capital (Production-of-Rent ratchet, kappa_qh*dln_k_dw) + LAND leg. LAND-PRDY/POPULATION/NAIRU (2026-06-23/24): the (1-kappa_qh) housing-land share grows with EFFECTIVE LABOUR SUPPLY (dln_pop_bar + dln_lambdaN + (1-u*) margin dln_emprate), per PEER-B ("the SUPPLY of housing land FF grows with working-age POPULATION, the EFFICIENCY lambda with labour efficiency") -> dwellings -> 1:1 under a productivity, population, OR NAIRU gain. dln_pop_bar==dln_lambdaN==dln_emprate==0 ex-shock => BIT-IDENTICAL. pairs with ln_QN_dw via ln_Leff_cyc.
```

## mn_xres_c

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2215</sub>

```text
MINING VA content per $ of RESOURCE exports, io_bridge five-sector partition (data/
io_bridge_coefficients.csv, mn_xres). RAW, not closure-rescaled, for the same reason as ag_xag_c:
mining is an UNROUTED sector, so this content is in no closure sum and Check H (a)/(b) neither
constrain it nor are touched by it.
```

## ln_N_eff

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2233</sub>

```text
CES labour INPUT LEVEL = pop x partrate x hours x (1-u*): +dln_emprate (NAIRU) + dln_lfp_star (participation) + dln_h_star (hours). LABOUR-SUPPLY-TRENDS (2026-06-24) -> all four margins move potential. Bit-identical ex-pop/lambdaN/NAIRU/participation/hours; trends g_y
```

## n_c

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2236</sub>

```text
kept only for provenance. The own-production G driver moved from POTENTIAL
to the DEMAND aggregate as w_gc*w_nm_g (= w_qn_nmk*theta_g_nmk exactly).
=== DEMAND-DETERMINED NON-MARKET (PEER-A HUC; NONMARKET_DEMAND_DETERMINED_SCOPING_2026-06-24) ===
Non-market VA contents per $ of each final-demand stream (data/build_io_bridge.py pubserv_va_per_dollar -> CSV).
Closure S_nmk = w_gc*w_nm_g + private n_i legs (incl. the ib mining strip) = w_qn_nmk = 0.1849 holds BY
CONSTRUCTION since 2026-08-02: n_* below are DERIVED = raw io_bridge x s_n, s_n = 1.270867308901 at the
PHASE 1 basis (was 1.245147987969), and are thereby chain-volume-consistent contents, no longer nominal io_bridge
coefficients (raw pins stay in data/io_bridge_coefficients.csv). w_nm_g deliberately NOT rescaled (belief-seam
reader :~3430 + ln_QN_g netting :~2614 + its own I-O provenance). The historical -0.0131 [superseded] wedge
(old sum 0.1718 vs 0.1849) is retired; guarded by dynare/aux/check_weight_closure.py (Check H). Derivation +
wedge-attribution caveats: research/model_build/accounting_identities/weight_closure_2026-08-02/SPEC_A_closure.md (sec 1.3, R3, R9).
```

## ln_QN_nm

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2245</sub>

```text
PEER-B-ARCH: labour-aug effective labour = (ln_N_eff+ln_lambdaN); ACTUAL capital ln_K_nm. nonlinear CES (intensive, k*=1). NAIRU-IN-LABOUR-SUPPLY (2026-06-24): NAIRU now rides ln_N_eff (which accumulates dln_emprate=(1-u*) growth) INTO the CES; the additive -kappa_unm*u_star_gap/100 shifter is REMOVED (pairs with dln_y_star_nm, bit-identical level<->growth).
```

## n_ib

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2248</sub>

```text
2026-08-02) = raw io_bridge pin 0.081823 [superseded] x s_n 1.245147987969. The raw
pin stays provenanced at data/io_bridge_coefficients.csv (n_c row, nominal_basic_price;
build_io_bridge.m writes it verbatim -- the 2026-07-27 Leg-E tag pointed there while
the literal WAS the raw pin; that lineage is kept on the record here).
@prov-exempt DERIVED 2026-08-02 closure rescale: literal = raw io_bridge pin 0.081823
(provenanced: data/io_bridge_coefficients.csv, nominal_basic_price) x s_n
1.245147987969; see research/model_build/accounting_identities/weight_closure_2026-08-02/SPEC_A_closure.md
```

## ln_Leff_cyc

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2254</sub>

```text
effective-labour-supply input anchor = pop x partrate x hours x (1-u*) x lambdaN: + dln_lfp_star (participation) + dln_h_star (hours) alongside dln_emprate (NAIRU). Moves the investment target ib_hat (capital) + mining/dwellings potential. Bit-identical ex-pop/lambdaN/NAIRU/participation/hours.
```

## s_crent

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2266</sub>

```text
===== EXPORT CONTENT SPLIT (2026-08-04, research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/SPEC.md) =====
m_x/n_x are TOTAL-export averages. The demand-driven export leg (RER b3_x*s_gap, world activity
b2_x*yhat_us) is economically NON-RESOURCE: resource volumes are price-rationed and already enter
production via dln_x_res = eta_xm*(dln_Q_m-g_qm) (register §5.44). Applying the total-export
average to the whole leg therefore UNDERSTATES the market VA content of a demand-driven export
change by 55% -- measured from the I-O partition, market content is 0.1615 for resource exports
vs 0.5255 for non-resource. That single mis-specification is the largest part of the export leak
(w_x*leak 0.0818 of the 0.2260 total; diagnostics/sd_gap_irf_decomp_report.txt 2026-08-04).
The *res legs are TYPED from data/io_bridge_coefficients.csv (five-sector partition, basis-rescaled
by the same s_m/s_n factors as m_x/n_x). The *nr legs are DERIVED as residuals, never typed, so
w_x_res*m_xres + (1-w_x_res)*m_xnr == m_x holds EXACTLY -- the split is a pure reallocation between
the two legs and Check H (a)/(b) closure is preserved bit-exactly. (Typed values would miss by
~1.1e-05, breaking (a)'s 1e-9 tolerance -- the derivation is load-bearing, not stylistic.)
Setting m_xres = m_x (and n_xres = n_x) reproduces the pre-2026-08-04 model bit-identically,
because the residual derivation then returns m_xnr = m_x.
✅ LIVE 2026-08-04. It was DISABLED for part of that day because it broke the old derived
  eigenvalue band; THAT BAND NO LONGER EXISTS. gates/check_bk.m now separates determinacy
  (bk_ok, n_exp==nsfwrd) from drift (drift_ok, a two-sided tripwire against a pinned MEASURED
  root), on the evidence in ROOT_DISPLACEMENT_RULING.md §4 that determinacy holds out to
  max|eig| = 1.1183, ~75x beyond where the band sat. A displacement is therefore an adjudicated,
  recorded re-pin, not a veto. MEASURED, not predicted (combined_displacement_probe.txt):
    max|eig| 1.088646 -> 1.089225 with the split alone (+0.000579 = +0.0532% of level);
    -> 1.089898 with the Stage F import-substitution channel (:1662) also live. n_exp ==
    nsfwrd == 3 at every configuration. Full-MCE unaffected; VAR passes. So this is
    specifically the HYBRID beta_uip jumper root. EIG_PIN.R2 re-pinned to 1.089898.

⚠ THE MECHANISM RECORDED HERE ON 2026-08-04 WAS WRONG, AND IS CORRECTED. It read:
    "the split makes dln_x_res live, and dln_x_res == eta_xm*(dln_Q_m - g_qm), so yhat_nm_dem
     acquires a NEW read of MINING OUTPUT, which propagates into the UIP jumper."
  That was an inference from co-occurrence and it is FALSE. Two independent measurements kill it
  (research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/xsplit_mechanism_probe.txt):
    (1) re-driving the correction off mining CAPACITY ln_QN_m -- which carries no q_m_gap at all,
        since ln_Q_m == ln_QN_m + q_m_gap -- gives max|eig| = 1.089225, IDENTICAL to six decimals.
    (2) setting eta_xm = 0 and b_xres = 0, which makes the correction term identically zero and
        removes the mining read completely, ALSO gives 1.089225264 -- equal to nine decimals.
  The correction term contributes EXACTLY NOTHING to the displacement.

  THE ACTUAL MECHANISM is the other half of the split, which nobody looked at: m_xnr is a DERIVED
  residual, so lowering m_xres necessarily RAISES the coefficient on the EXISTING read of dln_x,
  from m_x = 0.3388 to m_xnr = 0.5255 (+55%). dln_x is exchange-rate-driven twice over -- directly
  through b3_x*s_gap and again through its EC target ln_x_eq's gamma_x*s_gap leg -- and s_gap is
  the UIP jumper's own state. Re-loading it therefore raises the gain of the closed loop
    s_gap -> dln_x -> yhat_nm_dem -> pQ/n/ib -> i_10y/UIP -> s_gap.
  [stated] Severing the direct leg alone (b3_x = 0) removes 36% of the displacement
  (0.000579 -> 0.000369); [inferred] the balance runs through the gamma_x route, not separately
  tested. This is why the consumption split, a LARGER leg (w_c 0.55 vs w_x 0.25) reweighted by
  +20%, costs only +0.0057% while this one costs +0.0532%: dln_c has no exchange-rate leg at all.
  GENERAL RULE, now measured rather than assumed: the jumper-root cost of a demand-accumulator
  change is set by how tightly the READ VARIABLE is coupled to the UIP loop, NOT by whether the
  edge is new. See reader_rootdisp_sweep.txt for the per-class table.

  STATUS: LANDED. §1.-4 was adjudicated by the principal on 2026-08-04 and discharged: the
  derived band was deleted and replaced by bk_ok + drift_ok (ROOT_DISPLACEMENT_RULING.md §4).
  THE DISABLE SWITCH IS STILL LIVE AND STILL EXACT: setting *res == the total-export average
  makes the DERIVED residual return *nr == the same average, so both accumulators collapse to
  the pre-split w_x*m_x*(dln_x-g_x) form and the correction coefficient (m_xres-m_xnr) is
  EXACTLY ZERO -- no Jacobian entry, no coupling, bit-identical to the pre-split model.
  Evidence: research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/SPEC.md §4c, §4m.
===== CONSUMPTION RENT/NON-RENT CONTENT SPLIT (2026-08-04) =====
dw_c = 0.1766 of every consumption dollar is DWELLINGS VA, i.e. actual + imputed RENT. Rent is
proportional to the dwelling capital STOCK, which is predetermined -- so under a cyclical shock
rent consumption is ~flat, non-rent consumption falls roughly in line with total consumption, and
the MARGINAL dwellings content of a consumption CHANGE is ~0 even though the AVERAGE is 17.7%.
The model previously routed the whole consumption deviation at the AVERAGE content m_c=0.5279,
i.e. it sent 17.7% of every consumption fall to a sector that correctly cannot supply it. From
the I-O (dwellings row zeroed out of the consumption column): market content of a NON-RENT
consumption dollar is 0.6441 raw / 0.6347 model-basis, and the unrouted mining+dwellings+ag leak
per consumption dollar falls 0.2106 -> 0.0425 (-79.8%) -- ~41% of the whole identity gap.
NOT the §5.44 "blanket content rescale": that was rejected because rescaling m_j breaks
Sum w_j*m_j = w_qn_nm and reopens the permanent phantom wedge. Here the AVERAGE is preserved
EXACTLY -- m_crent/n_crent are DERIVED residuals, so s_crent*m_crent + (1-s_crent)*m_cnr == m_c
to machine precision and Check H (a)/(b) are untouched. Nor does it contradict §5.44 leg (1)
("dwellings IS demand-fed, LR 0.9636"): that long-run channel is the STOCK channel, which is
exactly what the rent leg below is driven by. Impact and long run are separated, not conflated.
RENT LEG DRIVER: dln_k_dw, the dwelling-capital accumulation (SS=0, predetermined, au_pac.mod
:2929). Short run it barely moves => rent leg ~0 => the whole consumption deviation routes at
non-rent content, which is the principal's requirement. Long run the housing-investment channel
moves the stock and rent follows, restoring the average content.
s_crent = 0.217552 is the GROSS-VALUE share of rent in HFCE (io_bridge), NOT dw_c.
DISABLE SWITCH: setting m_cnr = m_c makes the derived residual return m_crent = m_c, zeroing the
dln_k_dw coefficient exactly and collapsing the leg to the old w_c*m_c*(dln_c-g_c).
```

## ln_N_nmk

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2267</sub>

```text
net the full labour-SUPPLY trend (lambdaN + pop + (1-u*) via dln_emprate) AND the care-economy trend nmk_trend -> CYCLICAL public-employment leaf -> 0 for ANY trend leg (trend govt headcount incl. the care expansion is in ln_N_star). M8 FIX (2026-07-03, deep review): the old +(1-n_q_nmk)*nmk_trend top-up ADDED the care trend to the cyclical leaf -> 1sd eps_nt permanently shifted u_gap -0.23pp and (post-M2) left the cash-rate gap +0.15 %/q PERMANENTLY (natural-rate violation). nmk_trend now gets the same full-netting treatment as population/NAIRU/participation; demand-determined cyclical employment (eps_g -> yhat_nmk_dem -> dln_Q_nmk) is UNAFFECTED. Bit-identical ex-eps_nt/eps_y_nmk.
```

<sub>from `au_pac.mod` block comment, pre-split line 3786</sub>

```text
trend top-up makes the total trend->employment loading ~1 (Leontief); cyclical loading stays n_q_nmk
EMPLOYMENT-PRDY-NET (2026-06-23): subtract dln_lambdaN from the output-growth driver so a uniform productivity
gain (which lifts non-market VA via the aggregate-potential drag in ln_QN_nmk) does NOT raise public-sector
headcount -- govt workers share the economy-wide labour-efficiency gain (balanced growth / PEER-B). dln_lambdaN==0
for non-lambdaN shocks => BIT-IDENTICAL; SS(dln_lambdaN)=0 => BGP unchanged. (Was the dominant +0.078 of the residual.)
```

## dln_y_star_ag

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2272</sub>

```text
effective-labour-supply leg = pop + (1-u*) NAIRU margin (dln_emprate) + lambdaN. POPULATION-SCALE (2026-06-24) + NAIRU-IN-LABOUR-SUPPLY (2026-06-24): farm potential trends g_y=g_prod+g_pop so the pop & NAIRU DEVIATIONS pass through too (were inert). dln_pop_bar==dln_emprate==0 ex-pop/NAIRU => BIT-IDENTICAL. BGP +g_y; accumulates into ln_QN_ag.
```

## ln_N_ag

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2282</sub>

```text
Leontief farm-employment leaf (mirror ln_N_nmk); net the full labour-SUPPLY trend (lambdaN + pop + (1-u*) via dln_emprate) so this CYCLICAL leaf -> 0 for a lambdaN/pop/NAIRU trend (trend farm headcount is in ln_N_star); bit-identical ex-shock
```

## ln_QN_dw

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2286</sub>

```text
PEER-B-ARCH: ACTUAL dwelling capital ln_K_dw + land trend. LAND-PRDY/POPULATION (2026-06-23/24): +(1-kappa_qh)*ln_Leff_cyc = housing-land FF+efficiency grows with effective labour SUPPLY (pop+lambdaN, PEER-B both legs) -> dwellings 0.95 -> 1:1 under a uniform productivity OR population gain. Integral of dln_y_star_dw (+(1-kappa_qh)*(dln_pop_bar+dln_lambdaN)), bit-identical pairing preserved (d/dt ln_Leff_cyc = dln_pop_bar+dln_lambdaN). +kappa_qh*g_y absorbs the lag-offset of trending ln_K_dw(-1).
```

## share_VA_sum_nom

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2331</sub>

```text
closure check: residual = -100*iv_gap (inventories carry no nominal share) + the w_pq-vs-w_qn price wedge (equal-and-opposite (w_qn_nm+w_qn_ag-w_pq_nm) and (w_qn_m-w_pq_m) legs; nmk/dw wedges zero); NOT ~0 while iv_gap is open
```

## share_E_sum_nom

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2349</sub>

```text
expenditure closure check; imports enter with MINUS. NOT ~ sd_gap (claim retired 2026-08-03): measured std 7.94 and corr with sd_gap only 0.19 -- the star-target terms, the price block and the free-vs-error-corrected difference all sit between the two objects, so a low correlation is the predicted result, not noise
```

## q_iad_cnr

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2352</sub>

```text
----- the IMPORT-side mirror of the same split (2026-08-04) -----
Having split consumption's VA content above, the IMPORT content of the two consumption legs is now on
the wrong basis in the iad/iad_e blocks (:3552, :3561), for exactly the symmetric reason: those blocks
apply the AVERAGE consumption import weight w_iad_ne_c / w_iad_e_c to the WHOLE consumption deviation,
but the marginal consumption dollar is a NON-RENT dollar, and imputed rent is nearly pure domestic VA.
From the same five-sector I-O partition (data/io_bridge_coefficients.csv):
    import+net-product-tax content per $ of TOTAL consumption   leak_c    = 0.171851
    ... per $ of NON-RENT consumption                           leak_cnr  = 0.209293
    ... per $ of RENT  (DERIVED residual, not typed)            leak_crent= 0.037187  = 21.6% of average
so non-rent consumption is 1.2179x as import-intensive as the average consumption dollar and the iad
blocks UNDER-respond to a consumption shock by that factor on impact.
FORM: a pure RATIO pair, deliberately NOT a re-basing of mu_iad_*. The audit at :1953 rules the AU
re-basing of the wp1044 mu_j NOT promotion-grade and requires both twins to move together; a ratio
carries no French-vs-AU level content at all -- it says only WHICH HFCE lines move at the margin, which
is a composition fact and applies to the energy twin identically. That the SAME ratio is applied to the
energy twin is an ASSUMPTION (rent's energy-import share = rent's total-import share) and is disclosed
as such: no AU energy x rent/non-rent I-O split exists in-repo. Applying it to one twin only is what the
:1953 audit forbids, because it shifts composition BETWEEN the twins.
AVERAGE PRESERVED EXACTLY: q_iad_crent is a DERIVED residual, so
    s_crent*q_iad_crent + (1-s_crent)*q_iad_cnr == 1
to machine precision. The self-normalising w_iad_* shares, N_iad_ne/N_iad_e and the LONG-RUN uniform
import elasticity are therefore all untouched; this is an impact-vs-long-run REALLOCATION, the same
class as the VA split above, not a change in the level of the import response.
RENT LEG DRIVER: dln_k_dw, as above -- flat on impact, tracks the dwelling stock in the long run.
DISABLE SWITCH: q_iad_cnr = 1 makes the derived residual return q_iad_crent = 1, zeroing the dln_k_dw
coefficient (q_iad_crent - q_iad_cnr) exactly and collapsing both legs to the prior w_iad_*_c*(dln_c-g_c).
```

## chi_csup

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2381</sub>

```text
===== STAGE G (2026-08-04): SUPPLY-DETERMINED RESOURCE EXPORTS =====
THE DEFECT. An eps_q_m mining OUTPUT-gap shock raised mining GVA on the production side with NO
expenditure counterpart at all: the identity census had eps_q_m at -117.6%, eps_q_us at 62%,
and the whole G3a group at 11 shocks. The cause is that ln_x_eq (:~3730) anchors the resource
export share on mining CAPACITY ln_QN_m, and dln_x_res is only a DECOMPOSITION of a total that
the demand ECM fixes -- so when mining output rose, dln_x_res rose, dln_x_nonres fell by exactly
as much, and TOTAL exports (the expenditure item) did not move. Mining dug more and sold none.

WHY A RECONCILIATION LINE WOULD BE WRONG HERE. Stage A (cap_rec_E) and Stage E (sup_rec_E) each
booked an expenditure-side line because the counterpart was DEFINITIONAL -- the model already
knew the spending had happened and simply had not named it. eps_q_m is a genuine supply shock:
the missing information is behavioural, so a line in ln_Q_E would paper over a missing channel
rather than state a fact. SPEC.md §4j pre-registered exactly this distinction.

THE CHANNEL. Resource volumes are price-rationed (register §5.44, b_xres = 0), so they should
clear IMMEDIATELY, not through an adjustment-cost ECM built for demand-driven trade. dln_x
therefore gains a contemporaneous push equal to the resource leg's own utilisation-gap flow:
    chi_xsup * w_x_res * eta_xm * (q_m_gap - q_m_gap(-1))
NO DOUBLE COUNT WITH ln_x_eq, and this is the point of writing it on the GAP: the EC target
carries mining CAPACITY (ln_QN_m), which keeps flowing through the ECM untouched; the push
carries only the utilisation gap, which the target does not contain. q_m_gap is stationary, so
the push CUMULATES TO ZERO and the long-run export level and the BGP are both unchanged --
this accelerates the response to a target it does not move.

eta_xm IS NOW BEHAVIOURAL, WHERE IT USED TO BE INERT. Until this edit its only appearance was
the content-correction coefficient, which was multiplied by zero. It now sets how much export
volume a unit of mining output volume delivers. It is LEFT AT 1.0 -- one-for-one in volume is
the natural behavioural statement (the extra tonnes are shipped) and nothing in the repo
supports more. The identity-closing value is HIGHER (see the derivation at eta_xm, :~1823) for
a units reason, not a behavioural one, so imposing it would be an accounting device dressed as
an elasticity -- precisely what the coefficient policy says to disclose rather than do.
The residual that leaves is measured and reported, not hidden.

AGRICULTURE IS DELIBERATELY OUT OF SCOPE and eps_ag / eps_y_ag are NOT fixed by this. The reason
is structural, not neglect: the I-O bridge partitions exports into RESOURCE and NON-RESOURCE
only, and farm exports sit INSIDE the non-resource row (ag_xnr = 0.072954). ln_x_eq's separate
w_x_ag = 0.10 slice is therefore not commensurate with any content row -- 0.073 of a non-resource
dollar is 0.0355 of a total-export dollar, not 0.10. Building the farm push on w_x_ag would
route farm exports at non-resource content while claiming a third slice, i.e. it would close the
impact wedge by breaking the content partition. The honest prerequisite is a THREE-way export
content partition out of data/build_io_bridge.m. Recorded as owed.
MEASURED RESULT (identity census, 2026-08-04). The push is SURGICAL -- it fixes the shocks it
targets and moves NOTHING else, which is the strongest evidence the channel is the right one:
    eps_q_m  117.6% -> 41.7%      eps_q_us  61.5% -> 22.4%
    every other shock in the 76-shock census moves by +0.0 percentage points.
The ~42% residual on eps_q_m is eta_xm sitting at 1.0 rather than at the identity-closing value
(~1.22 on I-O import content, higher on the model's inflated one) -- i.e. it is the units gap
argued at eta_xm, left open deliberately rather than closed by imposing an unsupported
elasticity. It is a measurement, not an oversight.
⚠ HISTORY, 2026-08-05. That residual WAS closed on 2026-08-04 by imposing eta_xm = 1.2235, i.e.
by doing the thing the paragraph above says not to do; the paragraph was left standing and the
compiled model contradicted it. Both are resolved on 2026-08-05: eta_xm is back at 1.0 (so every
sentence above is true again) and the residual is routed by STAGE O (chi_ivm, :~2098) as a mining
INVENTORY position -- an accounting statement of where unexported mining output goes, which is
the same class of object as Stage M's iv_ag and is admissible where an elasticity is not.
===== STAGE H (2026-08-04): RENT CONSUMPTION IS DWELLINGS VA =====
THE DEFECT. eps_q_dw -- a dwellings supply shock -- moved dwellings VA on the production side
with NO expenditure counterpart: 109.3% on the identity census, and dwellings was the largest
single unrouted GVA block left (w_qn_dw = 0.0928).

WHY THE COEFFICIENT IS ONE AND WHY THIS IS NOT BEHAVIOURAL AT ALL. Dwellings VA IS actual +
imputed rent, and rent is simultaneously the production and the consumption of housing services
-- the SAME transaction, recorded on both sides of the accounts by construction. So a change in
dwellings output IS a change in household consumption of housing services. Nothing is assumed
about preferences or adjustment; this is stronger ground than Stage G, where the mining->export
link at least needed the price-rationing argument.

WHERE IT IS WRITTEN, AND WHY NOT IN THE PAC BLOCK. ln_c_level is the consumption PAC object --
discretionary, forward-looking, error-correcting to c_hat. Adding rent there would be wrong
twice over: it would put a supply-determined quantity inside a behavioural equation, and the EC
would then FIGHT it (b0_c*(c_hat - ln_c_level) turns negative and claws the rent back), which is
exactly what must not happen -- rent consumption is not optimised, it is imputed. So the push
sits in the DEFINITIONAL layer, at dln_c and ln_C, which stay mutually consistent (the level
carries s_crent*yhat_dw_gap and the growth rate carries its difference).

LEVEL, NOT CUMULATED. Rent consumption's level gap IS s_crent*yhat_dw_gap -- no accumulation is
needed or wanted. yhat_dw_gap is stationary, so the BGP, the SS and the consumption target are
all untouched, and ln_c_level keeps its own meaning.

ROUTING: the extra consumption must be valued at RENT content (m_crent = 0.1439), not at the
non-rent content m_cnr = 0.6347 the accumulators apply to a consumption deviation. dln_k_dw_use
carries that -- see its equation. Without it the push would be routed as if households had
bought more market-sector goods, converting a dwellings failure into a market-sector one.

THE ARITHMETIC CLOSES AT A COEFFICIENT OF EXACTLY 1 (checked before building, per unit of
yhat_dw_gap): GDP-E gains w_c*s_crent*(1 - rent import content 0.0416) = 0.11468; GDP-P gains
w_qn_dw = 0.0928 of dwellings VA plus w_c*s_crent*(m_crent + n_crent) = 0.01745 routed to
market/non-market, i.e. 0.11025. Those agree to 4%, with no free parameter.
```

## e_level

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2390</sub>

```text
UNITS FIX (2026-07-03, deep-review C1): e_level is PERCENT-class -- every consumer adds it to percent-class objects (pcm_f_level, p_oil_usd_level, dln_pcom in pi_Q_m/pi_au_food/pi_au_energy/pi_au_trad). The fraction-class s_gap delta therefore needs the x100 bridge (it was entering raw, making transitory FX->import-deflator pass-through ~1/100 of the estimated b_sr_pm); s_bar is already percent-class (inherits pcom_bar) and enters raw. Economics unchanged: nominal FX carries the FULL real RER change = trend (s_bar) + gap (s_gap); a permanent ToT appreciation (s_bar down) durably lowers e_level. Note pi_Q_m: the appreciation (-alpha_pQm*theta_rer_com*eps_tot_perm) PARTIALLY OFFSETS its explicit +alpha_pQm*eps_tot_perm USD-price lift (no same-direction double-count; Dutch-disease cushion).
```

## + eps_w;

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2458</sub>

```text
NAIRU-IN-LABOUR-SUPPLY (2026-06-24): removed the +kappa_w*(u_star_gap/100) NAIRU leg. It converted the population-relative u_gap into the NAIRU-relative gap (u-u*); now that the NAIRU is in ln_N_star (so u_gap=-ln_n_level IS already u-u*), the slack -kappa_w*pv_u_gap is correct and the separate leg is redundant -> it had injected a PERMANENT inflation wedge (pi_au_gap -0.0069) that fed the real WACC uc_k -> rKB_hat (x60) -> capital over-deepening. Bit-identical ex-eps_ustar (u_star_gap=0). -lambda_rw*rw_gap(-1) wage-norm EC (predetermined, 0 at SS)
```

## dln_n_star_bar

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2461</sub>

```text
trend employment = labour SUPPLY (HEADCOUNT) = pop x partrate x (1-u*): +dln_emprate (NAIRU) + dln_lfp_star (participation, EXTENSIVE). NOT dln_h_star (hours = intensive, no headcount effect). + share_n_nmk*nmk_trend (M8 FIX 2026-07-03): the care-economy expansion is TREND headcount (netted from the cyclical leaf ln_N_nmk) so reported ln_N = ln_N_star + ln_n_level still carries it. Bit-identical ex-pop/NAIRU/participation/eps_nt.
```

<sub>from `au_pac.mod` block comment, pre-split line 4017</sub>

```text
EMPLOYMENT-TREND FIX (2026-06-23): natural/trend employment = labour SUPPLY (population trend), NOT the
output-inverted "employment implied by output and productivity" (Delta yhat_nonfarm - dln_lambdaN/(1-alpha_k); historical -- alpha_k=0.45, param pruned 2026-07-25 D25-S2).
The old form made trend employment FALL when productivity rose (productivity outpaces output) -> a lambdaN rise
collapsed reported employment, incoherent with full-employment labour supply. Now a lambdaN rise leaves trend
employment unchanged (supply-pinned); the productivity gain shows up as output/wages. REPORTING-ONLY chain
(ln_N_star -> ln_N -> dln_prod_nf); u_gap/policy run off the SEPARATE cyclical ln_n_level -> ZERO IRF
effect. (Optional refinement: add participation lfp + trend-NAIRU u_star for LF*(1-u*); 2nd-order, deferred.)
```

## q_iad_xnr

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2477</sub>

```text
----- the IMPORT-side mirror of the resource/non-resource export split -----
Same defect and same remedy as the consumption rent/non-rent import split above, and it becomes
LOAD-BEARING once the push lands. iad/iad_e apply the AVERAGE export import weight w_iad_*_x to
the whole export deviation, but a resource export dollar is barely imported (leak_xres 0.079755)
while a non-resource one is heavily imported (leak_xnr 0.265111), against an average leak_x of
0.170018. So a supply-driven resource-export surge would drag in imports at 2.1x its true
content, and the extra imports would subtract from GDP-E with no production-side counterpart --
converting a G3a failure into a G2 one rather than closing anything.
    q_iad_xnr = leak_xnr/leak_x = 1.559312 ; q_iad_xres DERIVED so the average is exact.
FORM: a pure RATIO pair applied to BOTH TWINS, exactly as the :~2039 audit requires -- it says
only which export lines move at the margin, which is a composition fact, and it carries no
French-vs-AU level content. Applying the same ratio to the energy twin assumes resource exports'
energy-import share equals their total-import share; disclosed, as there is no AU energy x
resource/non-resource I-O split in the repo to do better.
This also SHRINKS the standing over-importing defect recorded in SPEC.md §4g (model export
import content 0.2850 vs I-O 0.1700) for the resource leg specifically, which is the leg the
push moves.
⚠ VALUE ADOPTED, AND IT IS NOT leak_xnr/leak_x. A first pass set this to the pure I-O
composition ratio 1.559312 and DEFERRED it, because it fixed what it should (eps_pc 13.8->1.6,
eps_wdr 20.1->5.6, eps_x 21.4->11.4) while pushing eps_pg 30.7->51.5 and eps_wnmk 31.1->51.7.
SPEC.md §4g had predicted exactly that: a compositionally-correct ratio on an inflated BASE
amplifies the level error instead of correcting it, since 0.2972 x 1.5593 = 0.4634 for the
non-resource leg. The base is now corrected at chi_iad_x, and with it corrected the right
composition ratio is the IDENTITY one -- what each leg's imports must absorb, renormalised so
the average stays exactly 1 -- rather than the raw I-O one:
    q_iad_xnr  = need_xnr / (w_x_res*need_xres + (1-w_x_res)*need_xnr) = 0.411832/0.241476
    q_iad_xres = derived residual = 0.330281  (= need_xres/0.241476, which it reproduces)
An independent grid search over (level, ratio) picked q = 1.70 as its best column, against this
derivation's 1.7055 -- an agreement worth recording, since the two routes share no arithmetic.
```

## w_x_ag_val

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2509</sub>

```text
===== STAGE I (2026-08-04): THREE-WAY EXPORT CONTENT, AND THE AGRICULTURE SUPPLY CHANNEL =====
The res/non-res split left FARM exports inside the non-resource row, valued at m_xnr = 0.5255
market VA -- while a farm export dollar is mostly AGRICULTURE VA. data/build_io_bridge.m was
extended this session to carve a third leg (the identical zero-the-other-rows construction the
resource leg already used; agri_pos was already computed), with the sector-by-sector identity
    m_x == s_xres*m_xres + s_xag*m_xag + s_xoth*m_xoth
ASSERTED in the builder to 1e-10, so a mis-carve is caught at the data step. This discharges the
"three-way export content partition" prerequisite SPEC.md §4n recorded as owed. Farm-export
dollar: market 0.310512 + pubserv 0.005620 + mining 0.009452 + agriculture 0.504758 + imports
0.169657 = 1.000000.

⚠ FINDING 1, AND IT IS A DEFECT ELSEWHERE: the I-O gross-value share of agriculture in exports is
s_xag_val = 0.039502, but ln_x_eq's rural slice w_x_ag is 0.10 -- 2.5x too high. The two are
different objects (w_x_ag was an "ABS 5368 ballpark" for the export TARGET; this is the I-O
content weight), and only the latter is identity-relevant, so w_x_ag is deliberately NOT touched
here. But an export target that loads farm output at 2.5x its actual export share is worth its
own look. Recorded, not actioned.

⚠ FINDING 2, AND IT IS WHY AGRICULTURE DOES NOT CLOSE: for the identity to close through exports
alone, total exports must rise 0.16569% per 1% of farm output -- i.e. FARM EXPORTS MUST RISE
4.19x FASTER THAN FARM OUTPUT. That is not credible, and the reason is structural: agriculture is
2.13% of GVA (w_qn_ag) but only 0.99% of GDP in direct farm exports (w_x*s_xag_val), so more than
three quarters of farm output serves DOMESTIC demand through the food chain. In a model where
market VA is demand-determined and farm VA is an exogenous weather AR, that domestic absorption
has no counterpart. eta_xag is therefore set to 1 -- farm exports grow WITH farm output, holding
the export share constant, which is the neutral and defensible statement -- and the residual is
MEASURED AND REPORTED rather than closed by an elasticity nothing supports. Expected closure at
eta_xag = 1 is 23.8% of the agriculture wedge; the other 76.2% is the missing domestic food-
absorption channel, which is a genuine modelling gap and is now quantified instead of implicit.
```

## chi_xagcap

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2542</sub>

```text
===== STAGE N (2026-08-04): the farm-export CAPACITY leg. =====
THE ASYMMETRY THIS REMOVES. Resource exports are supply-determined on BOTH margins:
    dln_x_res_cap = eta_xm*(ln_QN_m - ln_QN_m(-1) - g_qm)        <- CAPACITY (potential)
    dln_x_res_use = dln_x_res_cap + chi_xsup*eta_xm*d(q_m_gap)   <- plus the GAP (Stage G)
Farm exports had only the second half: dln_x_ag_use read d(yhat_ag_gap) and nothing else. So a
shock to farm POTENTIAL (eps_y_ag -> dln_y_star_ag -> ln_QN_ag) moved farm VA into GDP-P at
impact with NO export response at all, while the same shock to the GAP (eps_ag) did get one.
That is why Stage M closed eps_ag (88.2%% -> 11.8%%) and left eps_y_ag untouched at 84.1%%: every
farm export leg read the gap. This is the exact mirror of dln_x_res_cap, and it needs no new
elasticity -- eta_xag is the same physical object on both margins (farm export volume per unit
of farm output volume) and nothing in the repo supports it differing by margin.

⚠ WHAT IT DOES AND DOES NOT CLOSE, measured not assumed (probe_ag_disposition.m ->
ag_disposition_probe.txt, which closes on total agriculture VA to 4.0e-09). Of all agriculture
VALUE ADDED in the economy, by the final-demand component that generates it:
    consumption 43.7%%  |  exports 41.1%%  |  business GFCF 9.0%%  |  govt C 4.3%%
    dwelling inv 1.5%%  |  govt inv 1.4%%  |  inventories -0.9%%   (2021-22 was a farm DRAWDOWN)
and the export door opened up:
    DIRECT farm-product exports (xag)      23.4%% of all ag VA
    PROCESSED-FOOD exports (inside xoth)   17.0%%
    resource exports                        0.7%%
⚠ ag_absorption_probe.txt's "19.7%% direct exports" is the share of farm GROSS OUTPUT sold
abroad RAW. It is NOT the export share of farm VALUE ADDED, because processed-food exports
carry farm VA out through the *other* export leg. FINDING 2's independently-derived "eta_xag=1
closes 23.8%%" and this probe's measured 23.4%% direct-export share agree, which is a genuine
cross-check on both.
So this leg can carry AT MOST the 23.4%% direct-export door. The 17.0%% processed-food route runs
through xoth, where the Stage I content split values it at MARKET content and agriculture never
sees it; and CONSUMPTION at 43.7%% is the largest door of all and has no farm channel whatever.
Both remain open and are now QUANTIFIED rather than implicit -- that is FINDING 2's "missing
domestic food-absorption channel", finally given a number.
DISABLE SWITCH: chi_xagcap = 0 zeroes the capacity leg; dln_x_ag_use collapses to the Stage I
gap-only form and the pre-Stage-N model is reproduced bitwise.
```

## mu_iad_c

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2611</sub>

```text
Non-energy import IAD weights = wp1044 (Dubois et al., May 2026, references/FR-BDF-update.pdf) Eq (106)
contents, VERBATIM, minus the IG leg (0.205) which AUSPAC does not read. They ARE import contents; the
previous comment here ("import-CONTENT coefficients, NOT shares -- need not sum to 1") recorded AUDIT L7
(2026-06-11, research/MODEL_HISTORY_AND_FINDINGS.md:478) and was correct about the NOUNS. It is wrong
about the SLOT. wp1044 builds a LEVEL index D_MO = Sum_j mu_j*D_j (Eq 106) and takes its LOG-DIFFERENCE
(Eq 109), so its effective coefficient on dln D_j is the self-normalising share mu_j*D_j / Sum_k mu_k*D_k,
which sums to 1 BY CONSTRUCTION OF THE INDEX -- not by any claim that Sum_j mu_j*D_j = M (the level
mismatch is absorbed by the free constant beta0 = 4.70 in Eq 108). Proof of the reading from the source
itself: Eq (109) constrains the coefficient to one "in order to satisfy the balanced growth path
condition", which is coherent only if Delta d_MO = Delta ybar on a BGP; under a log-sum reading it would
be 1.278*Delta ybar and the restriction would violate the condition it states.
`iad` at :3316 instead applies mu_j DIRECTLY to (dln_j - g_j), i.e. Sum_j mu_j*dln D_j, which equals
dln(Sum_j mu_j*D_j) only if all mu_j are equal. They span 0.106-0.337.
MEASURED CONSEQUENCE: under a uniform +1% in every demand component (mining recombination included)
`iad` = 1.051580 against beta_m_ne = 1.00, while the energy twin gives 0.056530 against beta_m_e = 1.00
(a 17.69x UNDER-response). The two errors cancel to a total dln_m elasticity of 1.001828, which is why
every aggregate check passed. COMPOSITION is wrong: the implemented consumption leakage inside w_m*dln_m
is 0.042481 pp of GDP per 1% of C -- 35.1% of the 0.121000 these very contents imply.
VALUES BELOW ARE UNCHANGED pending the basis experiment (data/pac_blocks/iad_basis_experiment.m).
ANY FIX MUST MOVE BOTH TWINS IN THE SAME COMMIT: correcting non-energy alone takes the GDP-E closure
error from -0.042% to +1.085%, i.e. WORSE (Sum_j w_j - w_m = 1.000000 exactly, so the expenditure
identity closes iff the import elasticity is 1).
AUDIT 2026-08-04, research/model_build/accounting_identities/w_iad_audit_2026-08-03/IAD_AUDIT_v2.md sec 2.
TIER 1a (2026-08-04, IAD_AUDIT_v2.md sec 8.2): the kappa are DERIVED, never typed -- hand-typed
6-dp literals close the recombination only to ~2.5e-07, which a 1e-9 assert would fail; derived,
they close to 1.000000000000. Ordering is safe: w_c..w_m are set at :1588-1598 and w_ib_m at :1728.
RULE-NM: wp1044's contents are NON-MINING contents (France's I_B is essentially all non-mining);
AU mining capex carries its own content omega_m_imp, renormalised into s_iad_ne_ibm.
```

## rp_com

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2637</sub>

```text
COMFX commodity-news FX risk-premium wedge (fraction class, SS=0); /100 = visible percent->fraction bridge on dln_pcom (%/q). Register 4.3, see @#ifndef COMFX header comment for rationale + Phase-A K4/K5 verdict (K5 fired -- gated OFF by default).
```

## chi_iad_ih

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2641</sub>

```text
===== STAGE K, IMPORT SIDE (2026-08-04) =====
wp1044's literal is kept VISIBLE and multiplied by an explicit AU factor, the chi_iad_x pattern:
the provenance stays readable and the AU adjustment is separable and switchable
(chi_iad_ih = 1 restores wp1044 exactly). Unlike chi_iad_x this is NOT a free calibration -- the
target it solves to is the model's own re-measured requirement 1 - m_ih - n_ih = 0.246018, where
m_ih/n_ih are now the TRACKED io_bridge dwelling rows (see the m_ih note), so both ends of the
leg are data-derived and only the self-normalisation fixed point is solved for.
Solved as a FIXED POINT, not a one-shot ratio, because iad is self-normalising: raising mu_iad_ih
also raises N and partly gives the weight back. 1.687709 delivers 0.246018 to 0.0e+00.
TWIN RULE RESPECTED: mu_iad_e_ih carries the SAME factor, so no composition shifts between twins.
Derivation + assert: research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/derive_stage_jk_pins.m.
```

## + eps_s;

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2646</sub>

```text
FX reads the TRANSITORY commodity gap only (keeps s_gap STATIONARY). PERMANENT Dutch-disease appreciation REVERTED (2026-06-25): routing I(1) pcom_bar into the stationary s_gap made s_gap I(1) -> simulated variance blew up (check_moments s_gap 49x). The permanent real appreciation belongs in a RER TREND that exports/imports read (deferred; beta_s_perm parked). UIP FX: + real LONG-rate UIP gap leg; - alpha_s_nfa*nfa_gdp(-1) FX competitiveness stabiliser (lagged, SS=0)
```

<sub>from `au_pac.mod` trailing comment, pre-split line 2652</sub>

```text
2026-07-26 M6 WIRING FIX: this branch was silently missing "- beta_s_tot * pcom_gap" (present in the PVMODE_iuip==0 branch above), producing a wrong-signed Q1 s_gap commodity elasticity (-0.0134, i.e. AUD depreciates on a commodity boom) in REGIME=1 (full-MCE) and REGIME=2 (HYBRID) -- the two regimes designated for IRF/scenario work. Fix: added the identical term, SAME closed value beta_s_tot=0.0003 (UNCHANGED, not re-litigated), same regressor pcom_gap, same date t, same sign as the PVMODE_iuip==0 branch above (L3075) -- verified REGIME=0 bit-identical (max|delta|=0.000e+00) and all three BK gates untouched to 9dp. The 2026-06-09 (6c2cf64) "pure forward rate differential, no commodity term (foreign exogenous)" rationale for the original omission no longer governs: 6029160 (alpha_s_rlong) and 51207b8 (alpha_s_nfa) subsequently added two backward-dated DOMESTIC legs to this same branch -- one of which (NFA/FEER) delivers 78.09% (REGIME=2 HYBRID) / 84.25% (REGIME=1 full-MCE) of this branch's own Q13 commodity response -- so "pure forward differential" no longer describes this equation. [S1 CORRECTION, 2026-07-27: this comment previously cited 91.5%, sourced from research/blocks/trade_fx/m6_2026-07-26/M6_diagnosis.md §3, which computed the REGIME=2 total WITHOUT the beta_s_tot slice this fix adds two lines above (+0.1478 at Q13) -- an apples-to-oranges pre-fix/post-fix mismatch, not a re-measurement. The correct post-M6 shares (78.09% / 84.25%) are measured against the fixed branch and reported in research/sessions_archive/session_2026-07-27/B_m7_feer.md §1.3.] rho_s remains DELIBERATELY ABSENT here. RE-MEASURED 2026-07-30 (research/sessions_archive/session_2026-07-30/A_3141_claim_audit.md; scratch mods dynare/au_pac_A3141{ctl,rhos}_SCRATCH.mod, control byte-identical to this file and reproducing both pinned gate values exactly): adding rho_s * s_gap(-1) to this branch does NOT break determinacy in either forward regime -- n_exp==nfwd holds in both (HYBRID 3==3, full-MCE 11==11) -- and the full-MCE gate PASSES unchanged (max|eig| 2.216785 -> 2.216783, band 2.221267; the binding PAC-employment root is inert). The previous wording here ("load-bearing for the full-MCE BK gate") was FALSE on both nouns: it is not the BK condition and it is not full-MCE. What restoring rho_s actually does is displace the beta_uip jumper root 1.087599 -> 1.089274, which exceeds the HYBRID band 1.088043 by 0.11% -- so the HYBRID gate fails on eig_ok alone (7 of its 8 predicates still pass) -- and amplify the 100bp monetary s_gap peak 3.3-3.5x (-0.609 -> -2.148 HYBRID; -0.594 -> -1.968 full-MCE, both still inside the gate's own |s_gap|<5% bound). The 2026-06-09 (6c2cf64) basis for the original deletion -- "left full-MCE s_gap at -8% after the jumper normalization alone" -- no longer describes this model: alpha_s_uip has since gone 0.15 -> 0.0185 (8.1x), and the measured figure today is -1.97%. OPERATIONALLY: still do NOT add rho_s back -- a committed gate does fail -- but cite the HYBRID eigenvalue band, not determinacy, and not full-MCE.
```

## - rp_com

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2650</sub>

```text
COMFX: commodity-news wedge; this branch (PVMODE_iuip==1, REGIME=1/2) has no rho_s*s_gap(-1) term (rho_s==0 here), so the degenerate -rp_com form is the correct algebra, not a shortcut -- STILL TRUE after M6 (M6 does not add rho_s); do not quasi-difference this term
```

## mu_iad_ih

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2653</sub>

```text
PHASE 1 re-solve: 1.687709 -> 1.464597. The required ih import content
1 - m_ih - n_ih moved 0.2460 -> 0.2154 on the corrected I-O basis, and the
fixed point is re-solved against it (residual -2.8e-17); see
research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/phase1_pins.txt.
```

## chi_iad_x

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2659</sub>

```text
===== EXPORT LEG: IDENTITY CALIBRATION (2026-08-04) =====
wp1044's literal is kept VISIBLE and multiplied by an explicit AU factor, rather than replaced by
a new number -- the provenance the w_iad audit found broken in six places stays readable, and the
AU adjustment is separable and switchable (chi_iad_x = 1 restores wp1044 exactly).

THIS IS NOT A RE-BASING OF mu_j TO AU I-O. That is what the audit rules not promotion-grade, on
three stated grounds -- mu_ih unobtainable in-repo, a single-year 2021-22 nominal frame against
1993-2026 chain-volume shares, and no tracked artefact. None is engaged here: this calibrates ONE
leg so the MODEL'S OWN accounting identity closes, claims nothing about AU import content, and is
disclosed as a calibration. For scale, the audit's AU I-O value is mu_x = 0.1396 (0.1611 with
re-exports); this trim stops at 0.2510, well short of it.

THE DERIVATION (research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/derive_iad_export_calibration.m).
For a component j moving alone, GDP-E gains w_j*(1-content_j) and GDP-P gains w_j*routed_j plus
whatever the unrouted sectors do, so the identity wants imports to absorb exactly what is NOT
routed. Per export leg, from the five-sector I-O partition:
    resource     : mining VA now responds behaviourally (Stage G), market+pubserv are routed at
                   m_xres/n_xres  =>  imports need absorb leak_xres            = 0.079755
    non-resource : market+pubserv routed at m_xnr/n_xnr; the mining (0.0550), dwellings (0.0188)
                   and agriculture (0.0730) content of a non-resource dollar is NOT routed
                   =>  imports must absorb leak_xnr + those three               = 0.411832
    w_x_res-weighted required average content                                   = 0.241476
    the model implied                                                           = 0.297187
q_iad_xnr is average-preserving by construction, so it can only REALLOCATE between the two legs;
the level gap is what chi_iad_x closes. Solved as a FIXED POINT, not a one-shot ratio, because
iad is self-normalising -- lowering mu_iad_x also lowers N, which partly restores the weight.
The one-shot ratio 0.812540 undershoots; 0.744662 delivers 0.241476 to 5.6e-17.

⚠ AN EARLIER DERIVATION OF THIS WAS WRONG, recorded so the error is not repeated: it set the
scale to the required CONTENT (0.2415) rather than to the RATIO of required to current -- a units
error that reported the leg as "314% too high" and scored WORSE than baseline (census mean 19.9
vs 16.7). The q's are ratios of the two needs, so the level error cancelled out of them, which is
why q reproduced an independent grid search's choice while the scale did not.

MEASURED (identity census, 76 shocks that move output), with eta_xm at its identity value:
    mean 16.7 -> 12.5 ; median 13.0 -> 5.2 ; above 20%: 15 -> 11 ; above 10%: 49 -> 20.
AND IT MOVES EVERY OTHER LEG TOWARD ITS OWN REQUIREMENT, which is the evidence that this is a
calibration rather than a fit -- implied-content error vs requirement: c -0.0157 -> -0.0017,
ib -0.0817 -> -0.0659, ih -0.1838 -> -0.1746, gc -0.0268 -> -0.0206. That happens because
self-normalisation redistributes the weight the export leg gives up.
TWIN RULE RESPECTED: mu_iad_e_x carries the SAME factor, so no composition shifts between twins.
```

## tb_gap

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2682</sub>

```text
bounded EC-residual trade balance (nfa_gdp converges). UNITS FIX (2026-07-03, deep-review M4): x100 = fraction->percent bridge on the VOLUME gaps so they share the pp-of-GDP class of the percent-class pcom_gap ToT leg (pattern: gni_gap/inc_out_gap below). Pre-fix the volume legs were ~1/100 of the price leg.
```

## nfa_gdp

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2686</sub>

```text
-theta_nfa*(nfa_gdp(-1)-ss) stock-EC -> NIIP/GDP mean-reverts (stationary). UNITS FIX (2026-07-03, M4): x100 bridges the fraction-class s_gap delta into the pp-of-GDP class (1% depreciation -> +0.45pp NIIP reval, the measured FX exposure). NOTE: NOT report-only -- s_gap reads -alpha_s_nfa*nfa_gdp(-1) (live FEER stabiliser); only the kappa_nfa=0 wealth leg is off.
```

## rev_res_gap

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2699</sub>

```text
P2 (2026-06-25): resource royalties/CIT are a FLOW proportional to the observed price LEVEL -> a permanent ToT durably lifts the resource-fiscal flow. F7 (2026-07-04): NO LONGER report-only -- feeds b_G (live: sovereign premium + debt-rule transfers); gov_debt_res stays the sovereign-fund reporting satellite. chi_* calibrated ~Treasury/PBO commodity revenue sensitivities (0.011/0.009 pp-GDP per pp pcom).
```

## phi_iad_ig

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2702</sub>

```text
===== MISSING GOVERNMENT-INVESTMENT IMPORT LEG, ADDED 2026-08-04 =====
The iad twins carried legs for c, ib, ih, g(=GFCE) and x ONLY. There was NO dln_ig leg, so
general-government GFCF -- w_gi = 0.04 of GDP -- had an import content of EXACTLY ZERO. That is a
plain omission, not a content judgement: the demand accumulators have always routed government
investment at its OWN I-O VA content (w_gi*m_gi*(dln_ig-g_g); it borrowed m_ib until Phase 1), and the import
side simply never got the mirror. It shows up as the largest per-dollar leak of any expenditure
component in the identity table -- 0.3227 against 0.0817 for ib, the whole difference being the
missing 0.2409 of import content (SPEC.md §4b).
CONTENT USED: mu_iad_ib, the same coefficient the ib leg uses, for the same reason the VA side
uses m_ib -- government GFCF is ordinary non-mining capital formation. No mining-capex strip or
add-back applies here (there is no government mining capex), so the leg is the plain
mu_iad_ib*w_gi form with no omega_m_imp recombination.
SELF-NORMALISATION PRESERVED: the leg is added to N_iad_ne AND to the equation, so
Sum_j w_iad_ne_j == 1 still holds by construction and the uniform-demand import elasticity is
unchanged at 1. It DOES redistribute the existing weights (every w_iad_ne_j falls as N rises),
which is the intended correction -- the other components were absorbing ig's import content.
DISABLE SWITCH: phi_iad_ig = 0 removes the leg from BOTH the normaliser and both equations and
reproduces the pre-2026-08-04 model bit-identically.

[SUPERSEDED -- HISTORICAL RECORD ONLY. The deferral described in this block was RE-ADJUDICATED
 and REVERSED later on 2026-08-04; phi_iad_ig = 1 is LIVE. The reversal, with its three measured
 grounds, is the "RE-ADJUDICATED AND TURNED ON" block immediately below. Header marked 2026-08-05
 because a reader skimming for ⚠⚠ would otherwise take this as the current state.]
⚠⚠ BUILT, MEASURED, AND DELIBERATELY LEFT OFF (2026-08-04). This fix is CORRECT IN ISOLATION and
it makes the identity WORSE. Both halves of that sentence are measured, and the conflict is real
rather than an implementation error, so it is recorded here in full instead of being resolved
silently in either direction.

  (1) It improves fidelity to the I-O. Model-implied import content per $, against the AU
      five-sector partition, weighted |error| summed over components: 0.05592 -> 0.04130 (-26%).
      The ig row alone goes from an error of -0.2409 (i.e. ALL of it) to -0.0099.
  (2) It worsens the identity, which is this programme's stated success criterion:
        eps_i +6.2% -> +7.4% ; eps_c +2.3% -> +3.4% ; eps_g +2.3% -> +2.6%.

WHY BOTH ARE TRUE. iad is a SELF-NORMALISING index: the weights are mu_j*w_j/N and must sum to 1,
which pins the uniform-demand import elasticity at exactly 1. Adding a leg therefore RAISES N and
dilutes every other weight -- consumption's implied content falls 0.2200 -> 0.2113, exports'
0.2972 -> 0.2850. Those are moves TOWARD the I-O values, but the identity does not close against
the I-O; it closes against the model's OWN rescaled VA basis with mining/dwellings/agriculture
still unrouted. On that basis a lower import content means a LARGER per-dollar leak, and the
shocks measured above move consumption and exports, not ig.

WHAT THAT MEANS, stated plainly: the identity was closing PARTLY BECAUSE ig's missing import
content was being carried by an inflated consumption weight. That is error cancellation of
exactly the kind the :1953 audit condemns -- and this leg is what exposes it. Turning the leg on
removes one error and leaves the other one uncompensated.

SO IT IS DEFERRED, NOT REJECTED. It should land together with the Stage D content closure, which
routes the mining/dwellings/agriculture rows and so removes the leak the inflated weights are
currently standing in for. Landing it before then trades a measured regression on the stated
criterion for an improvement on a criterion the principal has explicitly struck
("Do not benchmark against ABS data; that is not the test").

ALSO RECORDED, because it is the largest single content error in the table and is NOT this leg's
doing: EXPORTS carry a model import content of 0.2850 against an I-O 0.1700 -- +68%, the biggest
mis-statement of any component, and in the OVER-importing direction. It partly masks the export
VA-content leak that Stage D-1 exists to close, so the two must be assessed together.
===== RE-ADJUDICATED AND TURNED ON (2026-08-04, after Stages J and K) =====
The §4g deferral above is SUPERSEDED. Three things changed, and all three are measured:
 (1) THE DATA OBJECTION FELL. §4g used mu_iad_ib as a stand-in because no gi-specific content was
     thought to exist. It does: COL_I(3) of io_tables_australia.xlsx Table 2 IS the
     general-government GFCF column (total 108041.9 AUD m against 457042.0 private and 41224.2
     public corporations), so data/build_io_bridge.m now emits gi's own five-sector partition.
     It VINDICATES the stand-in -- m_gi_io 0.667595 / n_gi_io 0.011392 are within 0.5% of
     m_ib/n_ib -- and gives the import side a tracked requirement: leak_gi_io = 0.302329.
 (2) THE STATED CONDITION IS MET. §4g said it "should land WITH the content closure that removes
     the leak the inflated weights are standing in for". Stages G/H/I routed mining, dwellings and
     agriculture; Stages J and K removed the two remaining per-dollar content defects and
     re-derived the closure scalars, which is exactly the error cancellation §4g named.
 (3) THE TRADE IS NOW MEASURED, NOT ASSUMED. On the identity census it takes eps_ig from 47.1%
     to 13.4% -- removing the largest non-agriculture accounting failure in the model -- and costs
     ~+0.5 on the census MEAN, spread thin across legs that lose a share of a fixed import budget.
WHY THE MEAN IS NOT THE CRITERION HERE. iad is self-normalising, so Sum_j w_j*content_j == w_m
EXACTLY: the import budget is 0.23 against a total requirement of 0.4621. Every leg is starved,
and the census counts SHOCKS -- ig is moved by one, so a shock-count metric will always prefer
starving it. The stated requirement is an identity SHOCK BY SHOCK, under which a component with
exactly zero import content is a first-order defect however few shocks reach it.
```

## ln_x_eq

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 2709</sub>

```text
RER = trend s_bar + gap (s_bar/100 = percent->fraction bridge, C1). Permanent Dutch-disease appreciation (s_bar<0) permanently LOWERS non-resource export competitiveness (I(1) level target only -> x_gap/dln_x stay stationary). Resource exports (w_x_res*ln_QN_m) rise via mining capacity, NOT hit by s_bar.
```

<sub>from `au_pac.mod` block comment, pre-split line 4334</sub>

```text
Export LR target: world-demand elasticity (beta_x) on the non-resource share; resource share (w_x_res) tracks
mining capacity ln_QN_m.
F10 CONVENTION (2026-07-04 industry-PAC audit, comment reconciliation): gamma_x = 0.4 is the TOTAL-basis RER
elasticity (calibrated -- AU can't identify it), applied un-scaled to the whole target. Under the maintained
doctrine that resource volumes are RER-inelastic (b_xres = 0, price-taker capacity exports), the IMPLIED
non-resource elasticity is gamma_x/(1-w_x_res) ~ 0.82 -- inside the literature band. The C1 note below
("resources NOT hit by s_bar") describes the DECOMPOSITION allocation, not this total-basis equation.
F8 LANDED (2026-07-04 Stage 5): + w_x_ag*ln_Q_ag agriculture slice -- drought/harvest shocks now reach
export volumes (previously absorbed by sd_gap). The trend re-split is SAFE under the maintained equal-trend
imposition: ALL legs trend at g_y exactly (g_world = g_x = g_qm = g_y and ln_Q_ag trends at g_y), so any
convex weights leave the target's drift at g_y; the feared beta_x/g_x re-pin is vacuous until the
equal-trend assumption itself is relaxed (T10). w_x_ag = 0.10 = rural share of total exports (ABS 5368
ballpark; vintage-check on re-estimation).
S2-EXPORTS DEFERRED -- TESTED AND REVERTED same day (2026-07-04 close-out; the definitive rationale):
re-pointing gamma_x at (pcm_aud_level - pQ_level_nm_cyc)/100 (the ECB-MC own-relative-price form, and the
object the import targets use) was IMPLEMENTED and PROBE-REJECTED: under a permanent NOMINAL depreciation
(eps_e_perm +10%) the belief-anchored VA-price self-EC (b0_pQ = 0.2577 toward piQ_hat ~ 0) fights the
theta_rer pull (0.0067) at ~38:1, so pQ_level_nm_cyc passes through only theta_rer/(b0_pQ+theta_rer) ~ 2.5%
of the nominal shock -> the wedge stays PERMANENTLY at ~+9.75% and the export LEVEL shifts +3.9% forever on
a purely nominal shock (money non-neutrality in trade volumes). The import side does NOT have this defect
(p_M_ne's target is pcm_aud-anchored -> full pass-through by construction). The RER (s_bar + s_gap) form IS
the real-competitiveness object for exports under this architecture; a genuine own-deflator export leg
needs the VA price to pass permanent nominal FX through -- i.e. the trending-target re-architecture
(known-terminal). NOT the earlier "missing non-resource deflator" story (that objection was wrong; this is
the real wall).
```

## om_iad_ibm

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2780</sub>

```text
STAGE J (2026-08-04): the mining-capex import content is now a SWITCHED slot in both twins.
At chi_mcapex = 0 om_iad_ibm == omega_m_imp bitwise and om_iad_e_ibm == 0, so N_iad_ne is
unchanged term-for-term and N_iad_e gains an exact +0.0 -- bit-identical either way. At
chi_mcapex = 1 mining capex carries the SAME import content as any other capital-goods dollar
(mu_iad_ib / mu_iad_e_ib), which makes both iad carve-outs algebraic no-ops. See the note at
the phi_mcapex_dom assignment for why that, and not omega_m_imp, is what the data supports.
(om_iad_e_ibm is assigned below, after mu_iad_e_ib -- the parameter block is sequential.)
```

## mu_iad_e_c

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2797</sub>

```text
Energy import IAD weights = wp1044 Eq (107) contents, VERBATIM, minus the CG leg (0.008). NB the value
mapped to dln_g below (0.009) is wp1044's IG coefficient, not its CG coefficient (0.008) -- the non-energy
twin maps the same model variable dln_g to CG (0.106) correctly, so the two twins read two different source
columns. Immaterial in magnitude; recorded because it is a transcription slip.
SAME SLOT DEFECT AS THE NON-ENERGY TWIN (see :1821 and IAD_AUDIT_v2.md sec 2.2), AND FAR LARGER HERE:
under a uniform +1% in every demand component, with mining capex stripped and no add-back (:3320),
iad_e = 0.056530 against beta_m_e = 1.00 imposed at :1843, and iad_e enters dln_m_e at :3370 with a
LITERAL UNIT COEFFICIENT -- a 17.69x UNDER-response, i.e. beta_m_e's imposed unit elasticity is nullified.
This partly cancels the non-energy twin's +5.2% OVER-response, which is why the aggregate dln_m elasticity
is 1.001828 and no aggregate check ever caught either. THE TWO TWINS MUST BE CORRECTED IN THE SAME COMMIT.
An AU energy/non-energy content split IS derivable in-repo: Table 2's P6 row of data/io_tables_australia.xlsx
is indexed BY PRODUCT, so energy products are identifiable by IOIG code 601/701/1701 (first cut 2026-08-04:
mu_e_c ~ 0.003; energy = 65,914/589,795 = 11.18% of total imports). It is subject to the same frame and
mu_ih limits as the non-energy re-basing and is NOT promotion-grade. The re-LINEARISATION, by contrast,
needs no AU data at all.
```

## gamma_m_pne

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2832</sub>

```text
CONSERVATIVE FLOOR -- not as "AU can't identify it", and not as a midpoint.
(i) results_imports_dl.txt's annotation "gamma WRONG-SIGNED (+) -> AU cannot identify
relative price" is FALSE: it is a REPORTING error, not a sign. The recovery needs a
/100 (percent-class LHS on a FRACTION-class s_gap_proxy, prepare_trade_price_data.m:163)
and a SIGN FLIP (s_gap_proxy up = AUD APPRECIATION; model s_gap up = DEPRECIATION -- the
convention is written down at estimate_rer_commodity.m:9-12 and the trade estimators
never apply it). Corrected, EVERY AU estimate is RIGHT-signed.
(ii) Identification nonetheless FAILS, for a better reason: ln_m and ln_d_iad are NOT
cointegrated (Step-1 residual/penratio ADF -1.31 const+trend; Step-2 ECM t on z(-1)
= -1.98 against a Banerjee/MacKinnon 5% cv near -3.5..-3.8), so every Step-1 t-ratio is
non-standard; HAC(NW8) on the production spec gives t = +1.58.
(iii) The MAGNITUDE is not pinned and this value is a FLOOR, not a centre. Levels
coefficients on a STATIONARY regressor are attenuated: with rho(s_gap) = 0.7846
(half-life 2.4q) against an import half-life ~14q at b0 = 0.048, the attenuation factor
is b0*rho/(1-(1-b0)*rho) = 0.1488 (6.7x). The production levels read -0.54 therefore
implies roughly -3.6 unattenuated, and every unattenuated ADL/ECM read on AU data is
LARGER in magnitude than 0.40 (measured -0.60 to -6.6 across specifications, several on
statistically meaningless denominators -- NO INTERVAL IS QUOTABLE). -0.40 is retained
because tripling |gamma_m_ne| triples the FX->trade->yhat->Taylor loop gain in a model
with 0.0396% of HYBRID band left (check_bk.m:92-108). For reference, wp1044's own
non-energy relative-price elasticity is beta1 = 1.05 with s.e. 1.16 -- insignificant in
France too, on a different regressor (p_X - p_MO, not the RER).
See research/model_build/accounting_identities/w_iad_audit_2026-08-03/IAD_AUDIT_v2.md sec 4.3-4.4.
```

## b1_m_ne

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2858</sub>

```text
fix-fleet A1: corrected A2304098T SA series; N=126 at the time, 131 on the 2026Q1
vintage). The cited t=-2.01 is the STEP-2 ECM statistic on z(-1), whose null
distribution under NO COINTEGRATION (Banerjee/Boswijk) has a 5% cv near -3.5..-3.8,
NOT -1.96: at -2.01 (replicated -1.98, 2026-08-04) it FAILS TO REJECT no
cointegration, and ln_m/ln_d_iad are not cointegrated in any specification tested
(IAD_AUDIT_v2.md sec 4.4). The model-basis re-estimation -- all five iad legs
demeaned as :3316 demeans them, ln_m HP1600-detrended as :3309/:3324 imply, no
deterministic trend -- returns b0 = 0.1100 (t -3.48), i.e. 2.3x this value; that
discrepancy is OPEN and is not resolved by this comment. Register Leg-E / T3.
pre-fix 0.0618 was estimated on wrong series A2304223T Trend OTC, re-transcribed by 0a1c195 off a stale cache)
```

## beta_m_e

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 2869</sub>

```text
not zeroed (pre-COVID subsample 0.2003 t=2.23 supports nonzero); pre-fix 0.2320 was Trend-inflated)
Energy import ECM (5% of imports by w_m_e). The parenthetical "no AU split" previously here is FALSE: an
AU energy/non-energy split IS derivable from data/io_tables_australia.xlsx (Table 2's P6 row is indexed by
PRODUCT; IOIG 601/701/1701 give energy = 11.18% of total imports, derived 2026-08-04). w_m_e = 0.05 is an
ABS 5368 merchandise-trade share and is a DIFFERENT concept from the I-O content share -- the divergence is
a register item (T3-8), not an asserted error.
PROVENANCE, checked line by line against wp1044 (references/FR-BDF-update.pdf) 2026-08-04:
  beta_m_e  = 1.00  == Eq (110)'s literal unit coefficient on d_MNRJ.                        OK
  gamma_m_e = -0.19 == Table 3.8.6 beta0.                                                    OK
  b0_m_e    = +0.11 == Table 3.8.7 beta2 = -0.11 under AUSPAC's m_e_gap = target - level.    OK
  b1_m_e    = +0.38 vs Table 3.8.7 beta1 = -0.38 on Delta m_NRJ,t-1 in Eq (111).             *** SIGN FLIP ***
The AR(1) has no convention flip to absorb the sign: :3370 uses it as "+ b1_m_e*dln_m_e(-1)", so a DAMPING
term is compiled as an AMPLIFYING one. The cumulative response of dln_m_e to iad_e is 1/(1-0.38) = 1.613 as
compiled against 1/(1+0.38) = 0.725 at the source value -- 2.2x, on the same leg any IAD renormalisation
moves. Dynamic consequence NOT MEASURED. This is an ESTIMATION decision for the human and must NOT be
bundled into a renormalisation commit (it would make an eigenvalue move un-attributable against the 0.0396%
of HYBRID band left, check_bk.m:92-108). Register T3-7.
Note also: wp1044 Eq (111) puts 1.26 (Table 3.8.7 beta0) on Delta d_MNRJ where :3370 puts a literal 1, with
an explicit (1-beta0-beta1)*Delta ybar BGP-restoring term AUSPAC omits (coherent in deviation form).
See research/model_build/accounting_identities/w_iad_audit_2026-08-03/IAD_AUDIT_v2.md sec 1 item 13, sec 6.4.
```

## @#if (REGIME == 0) || (PVMODE_yh == 0) || (PVMODE_ugap == 0)

*section*

<sub>from `au_pac.mod` block comment, pre-split line 3049</sub>

```text
=== INSULATED BELIEF VAR (REGIME=0 only) ====================
Shadow copies (b_*) of the GE-feedback belief-VAR states. Under pure-VAR the pv_*_var objects read THESE
instead of live gaps, forming the belief from a self-contained, GE-decoupled companion -- breaking the live
i_gap->pv->s_gap->trade->yhat->Taylor->i_gap resonance that blows up the un-insulated pure-VAR.
Compiles whenever ANY PV object uses its VAR branch (REGIME=0, or REGIME=2 real-side pv_yh/pv_u_gap).
```

## LT_M

*trend var*

<sub>from `au_pac.mod` block comment, pre-split line 3064</sub>

```text
===== TRENDING-SS levels via Dynare log_trend_var/log_deflator =====
TRENDING form: Dynare detrends by the declared log-trend internally, so the DETRENDED system == the old
de-drifted system => bit-identical dynamics, but reads as a trending I(1) level. steady_state_model sets the
DETRENDED SS. ln_m_level is the self-contained pilot (feeds nothing live; pure GDP-identity report).
```

## LT_RW

*trend var*

<sub>from `au_pac.mod` block comment, pre-split line 3103</sub>

```text
===== LEVELS-MIGRATION (2026-06-18): DEFLATOR/FX BLOCK to ECB-BASE trending-levels =====
Governing design: ALL nominal deflators trend at the SINGLE anchor pi_ss_au; commodity/FX legs are
DRIFTLESS real-relative-price RWs (log_growth_factor=0). Keeps one nominal anchor (correct monetary-model
property), every ECM gap stays SS=0 => bit-identical. (LEVELS_MIGRATION_EXECUTION_PLAN_2026-06-18.md)
B1: driftless commodity/FX leaves (dln_pcom/pi_Q_m/pi_Q_dw=0 at SS) — a 0-growth detrend is a no-op.
```

## prop_H_real_gap

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 3105</sub>

```text
P2 (2026-06-25): household property income reads the OBSERVED price level -> permanent ToT windfall durably lifts dividends/consumption (channel empirically tiny). Bit-identical for transitory.   // +ToT income leg: commodity windfall -> domestic dividends (Option A; pcom_gap in %, /100 -> fraction; SS=0)
```

## parameters

*section*

<sub>from `au_pac.mod` block comment, pre-split line 3133</sub>

```text
ln_N (employment) stays de-drifted: it is entangled with the agriculture/non-farm carve (-> live potential),
so trending it would require co-trending ln_N_ag + the non-farm chain. Employment-as-deviation is defensible.
============================================================================
=== ECB-MC App E/F gap-closure ===
Theory targets imposed; speeds calibrated-with-anchor (// FLAG marks a future-estimation candidate). Objects
land bit-identical first (live coefficients = 0).
```

## ph_eq

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 3145</sub>

```text
OTC-B: -theta_stamp*tau_stamp_gap = stamp-duty capitalisation (higher duty -> lower house-price target). beta_phy/beta_phuc=0 (cyclical legs retired); beta_rent_ph/theta_uc/theta_stamp are the levels loadings
```

## phi_df

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 3162</sub>

```text
F7b RESCALE (2026-07-04): the imposed elasticity is a LR semi-elasticity (2bp of premium per pp of
debt/GDP). In honest fraction-class w_G units that is 2.0 per ratio unit AT THE LONG RUN; the flow
coefficient into the rho_cp=0.85 AR must be de-amplified by (1-rho_cp): phi_db = 2.0 x 0.15 = 0.30.
(The old 0.02 rode two errors at once: 100x-hot rate legs in w_G and no 1/(1-rho) de-amplification.)
Verified: 100bp monetary recession -> cp_gap ~ +7bp; 10% commodity boom -> ~ -2bp. AAA-plausible.
```

## b_pi_au_gap

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 3220</sub>

```text
belief Phillips uses the FROZEN companion vintage (*_belief params), not the live GE block, so b_* matches
the h-generating companion. gamma_oil_belief != live gamma_oil.
gap combination at the h-generating companion vintage: ag has no belief state, so its carved weight
folds back into the market leg (w_qn_nm + w_qn_ag = 0.6043 = pre-carve aux w_qn_nm -- mass sums to 1).
```

## piQ_hat

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 3243</sub>

```text
GAP RE-POINT (2026-08-02, register §1.-4): activity leg reads the REALIZED identity gap yhat_nm_dem/w_qn_nm
(own-units), not the damped proxy. SEAM (documented, :2204/:2230 precedent): the aux_pQ_nm.mod belief mirror
still carries the proxy-space law — h_pac NOT regenerated (the belief-regen route is the tested-and-rejected
-1.405% trap, 6628a61). Belief companion untouched.
```

## pac_expectation_pac_c

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 3251</sub>

```text
MCE-PAC (m=1): hand-rolled forward recursion. NOT a native pac_expectation(pac_c) because native
trend-component PAC on the I(1) target is architecturally blocked (ln_QN's law uses the contemporaneous
dln_y_star increment, which a trend_component target forbids; and the stationary belief states can't be
all-I(1) companion members).
```

## c_hat

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 3278</sub>

```text
permanent-income (OCOR) target; income base NET of the own-production G slice (ln_QN_cyc-ln_QN_g). Rate terms
/100 (percent->fraction). + a_c_w*wealth_gap (wealth anchor) + beta_c{l,t,p}*income_gap_i (permanent-income legs).
ADDITIVE form (not the ECB income-minus-wealth deviation): every term is already a detrended SS=0 gap, so the
subtraction is unnecessary (it would also flip the wealth sign). All lagged (predetermined). The wealth/income
regressors are NOT belief-companion states -> documented seam, h_pac_c unchanged, no regen.
F9 (2026-07-04 industry-PAC audit): income base additionally NETS the foreign-owned mining capacity slice
phi_fo*w_qn_m*ln_QN_m_cyc -- GDP != GNI for a ~70%-foreign-owned mining sector. The dividend route already
nets the leakage (alpha_prop_com estimated on the HOUSEHOLD series); the perm-income route was counting
mining capacity as domestic income 1:1 (inconsistent, inflated the permanent-ToT consumption response).
Mirrors the ln_QN_g own-production netting (same de-drifted potential-slice class).
```

## ib_hat

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 3295</sub>

```text
non-mining business-inv PAC target = structural CES user-cost: capital-inclusive potential - sigma_nm*rKB_hat.
ANCHOR RESTORED to ln_QN_nm_cyc (ECB-MC OITR-faithful) 2026-08-01, A2 adoption stage 1. History: the anchor was
moved to the exogenous ln_Leff_cyc because under the OLD frozen belief-VAR h-literal expectation the capital-
inclusive anchor fed a self-reinforcing capital->output->target->capital loop (k* drifted to +0.32). Under the
CURRENT analytic growth-neutral kappa expectation (below) the loop is damped: re-tested 2026-08-01, k* wedge
-0.0037% at H=200 under a permanent +1% TFP step, monetary IRF within 0.14% of the ln_Leff_cyc form
(research/model_build/expectations_pac/A2_pac_targets_2026-08-01/A2_DEEPDIVE.md par.6, evidence/v_e1ib_results.txt). REGIME=0-evidence; the
REGIME=1 recursion loads ib_hat growth only, so the swap propagates identically in all regimes (gated all 3).
```

## n_hat

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 3336</sub>

```text
POPULATION-DOUBLE-COUNT FIX (2026-06-24): n_hat is the target for the CYCLICAL employment ln_n_level_nm, which
feeds the cyclical aggregate ln_n_level used in u_gap=-ln_n_level and ln_N=ln_N_star(trend)+ln_n_level(cycle).
For that split to be coherent ln_n_level must be a mean-zero GAP -> n_hat must be a cyclical deviation, NOT carry
the labour-SUPPLY level. The prior (ln_Leff_cyc - ln_lambdaN)=population LEVEL term leaked the population trend into the
cyclical block: a permanent +1% population gave n_hat->+1 -> ln_n_level_nm->+1.6 (PAC n_hat-loading amplifies) ->
ln_n_level->+1.1, so (a) ln_N double-counted (ln_N_star+1.0 AND ln_n_level+1.1 = +2.1) and (b) u_gap spuriously
read -0.74 (not normalised by the LF trend) -> permanent Taylor rate +0.48, even with the output gap closed
(Okun violated). The population/labour-supply trend is ALREADY carried by ln_N_star (= cumulative dln_pop_bar);
the cyclical n_hat must not double it. Dropping the level term -> n_hat is purely cyclical (->0 in the LR; SR
employment response stays via the b5_n*yhat_nm accelerator + the PAC in ln_n_level_nm). The term was identically 0
for every non-population shock (lambdaN: ln_Leff_cyc-ln_lambdaN=0; all others: dln_pop_bar=0) -> BIT-IDENTICAL except
eps_pop_bar. (Supersedes the 2026-06-23 lambdaN-netting form, which netted ln_lambdaN but still carried the population level.)
F1 RESTORATION (2026-07-04 industry-PAC audit): the CYCLICAL output leg a_n_y*yhat_nm(-1) is restored. The
population-double-count fix above removed a LEVEL labour-supply term; the a_n_y leg it took with it is the
STATIONARY gap leg (unit LR output elasticity) that the aux_employment_nm companion still carries and that
h_pac_n_nm was minted under -- without it the PV forecasts target growth the live target never delivers
(PAC contract broken) and REGIME=1 employment cyclicality collapses. yhat_nm is mean-zero, so neither the
population nor the TFP trend leak recurs (both drove LEVEL terms, not the gap leg).
S4 (2026-07-04): +a_n_rw real-wage-LEVEL dent (percent->fraction /100 bridge; estimated gate G3). ln_rw_level
is not a companion state -> documented belief seam (small leg, c_hat precedent); aux var_n unchanged.
GAP RE-POINT (2026-08-02, §1.-4): a_n_y reads the realized identity gap (own-units). SEAM: aux_employment_nm.mod
belief mirror unchanged (documented seam, no h_pac regen — see piQ_hat note above).
```

## pQ_level_nm

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 3370</sub>

```text
VA-price keystone, TRENDS at pi_ss_au. Self-EC, momentum, and theta_rer read the de-drifted companion
pQ_level_nm_cyc so they stay stationary; +pi_ss_au offset makes the diff SS = the trend (detrended ==
production, bit-identical). Belief reads piQ_hat + gaps, NOT pQ_level_nm => no h_pac regen.
Explicit accumulator (not diff(): a diff() aux on a trending var would default its SS to 0, not pi_ss_au).
+theta_cost A1 intermediate-cost EC leg (default theta_cost=0 -> term inert, bit-identical; see param block)
```

## pac_expectation_pac_ib_nm

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 3390</sub>

```text
FR-BDF growth-neutral PAC (replaces the frozen belief-VAR literal, which was minted for the OLD mean-reverting ib_hat and
injected a permanent +0.22 once ib_hat was re-anchored to a persistent driver). For a target that error-corrects to
a persistent driver X = (ln_QN_nm_cyc - sigma_nm*rKB_hat), the discounted expected target growth is kappa_pac_ib*(X - ib_hat),
kappa = b0_ib*(1-rho_ib_aux)/(1-(1-b0_ib)*beta_pac*rho_ib_aux). -> 0 in the LR (ib_hat=X) so investment converges to the
target. MUST anchor the SAME X as ib_hat or the EC and expectation fight (A2 adoption 2026-08-01: X switched to the
capital-inclusive ln_QN_nm_cyc together with ib_hat above). Backward (no forward jumper) -> REGIME=0/2 compatible.
```

## diff(ln_ib_level_nm) =  b0_ib*(ib_hat(-1)-ln_ib_level_nm(-1)

*section*

<sub>from `au_pac.mod` block comment, pre-split line 3401</sub>

```text
SR accelerator = ECB-BASE GROWTH form (adopted 2026-08-02, second pass, §1.-4): b3_ib multiplies the lagged
CHANGE of the realized identity gap (own-units) — the WP2315 theta·Δy(-1) convention — which (a) matches
b3_ib's own estimation pedigree (0.69 was estimated on the Δ(df) GROWTH gap, see :~4493), and (b) removes the
multiplier-accelerator loop at source: the level form closed dln_ib -> ln_Q_nm_dem -> resid -> b3_ib and needed
theta_dem=0.15 to damp; the growth form is loop-safe at theta_dem=0.05 (all-real spectrum, evidence/gapfix/
v_gf_005). Level-form record: monetary yhat -0.352 @Q7 at theta 0.15; growth form -0.372 @Q8 at theta 0.05.
```

## yhat_nm

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 3444</sub>

```text
non-mining-market DAMPED PROXY. Since the 2026-08-02 gap re-point (register §1.-4) this is a genuine
belief/expectation state ONLY: its live readers are the four frozen h_pac_* h-vector terms; every
behavioural reader (piQ_hat, n_hat, pQ/ib/n hosts) now reads the REALIZED identity gap
yhat_nm_dem/w_qn_nm. (The pre-2026-08-02 version of this comment claimed BELIEF-ONLY while five
behavioural readers existed, and claimed LAGGED forcing while yhat_dom enters contemporaneously —
both corrected.) Stationary AR(rho_ynm=0.30) on contemporaneous forcing; rho_ynm=1.0 remains explosive
(re-confirmed 2026-08-01: max|eig|=1.0173, DSR/u_meas_bev/share_c_nom eigenvector) — do not re-chase.
```

## piQ

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 3515</sub>

```text
DIVISIA REWEIGHTING REPORT on the fixed-weight GDP deflator: base = D pQ_level (the w_pq_* composite);
the +(1/100)*Sum term is the RECENTRED reweighting correction -- LAGGED nominal-VA-share deviation x
(sector cyclical inflation MINUS aggregate cyclical inflation). Recentring (2026-08-03) makes the
correction a PURE reweighting: invariant to a uniform rise in all sector deflators even though the four
share-deviation weights need not sum to zero. Agriculture folds into the nm leg (ag VA rides pQ_level_nm,
the same fold-in convention as share_Qag_nom and the belief-gap combination in b_pi_au_gap).
Every factor is an SS-zero deviation => each product is SECOND-ORDER: identically zero at order=1
(production bit-identical), live under the nonlinear backward solve (gates/check_nl.m payload block).
DISCLOSED OMISSION (adjudicated 2026-08-03): relative to the exact five-sector Divisia
Sum_i S_i(-1)*pi_i, piQ omits (i) the FIRST-ORDER composition term (pi_ss_au/100)*share_VA_sum_nom(-1)
(post-overlay-fix this reduces to the inventories slice: iv_gap carries no nominal share) and (ii) the
w_qn-vs-w_pq fixed-weight base wedge. Wiring (i) would be a live order-1 dynamic change (battery+repin)
and is deliberately NOT adopted: piQ stays the FIXED-WEIGHT deflator at order 1 BY DESIGN.
gates/check_nl.m measures both omissions beside the payload ((A)/(B)/(C) decomposition).
Each Divisia diff subtracts the constant trend so it is the CYCLICAL sector inflation (SS=0); Dynare's
log_deflator detrending consumes these offsets in the generated files.
```

## pcom_bar

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 3565</sub>

```text
=== sector potential-output growth + the MINING supply block ===
Mining = thin SUPPLY block: commodity-price (ToT) gap -> lumpy mining inv -> mining capital -> capacity
RATCHET for mining potential. NO PAC, NO factor-cost FOC, NO hysteresis. dln_y_star = VA-weighted sum of the
sector growths => ln_QN_recon == ln_QN by construction.
```

<sub>from `au_pac.mod` block comment, pre-split line 3570</sub>

```text
=== COMMODITY-PRICE TREND + CYCLE (P1 refactor 2026-06-25; P2 mining 2026-06-25) ===
Explicit driftless long-run trend LEVEL (pcom_bar, zero real growth, shifted by the permanent ToT shock) + an
OBSERVED real price LEVEL (pcom_level) that ERROR-CORRECTS to the trend + gap = level - trend. Replaces the
old "pcom_gap = rho_pcomgap*pcom_gap(-1) + dln_pcom" dampened accumulator, which was algebraically already an
EC to a FIXED 0 (Delta pcom_gap = dln_pcom - (1-rho_pcomgap)*pcom_gap(-1)). The EC speed = (1-rho_pcomgap), so
for TRANSITORY shocks (pcom_bar==0) pcom_gap follows EXACTLY the old law => those IRFs BIT-IDENTICAL.
P2 (mining): pcom_bar is driven by the permanent ToT shock eps_tot_perm, and MINING reads pcom_level (below) so a
permanent commodity price reaches mining capex/capacity. P2-later re-points fiscal/income/FX; P3 re-estimates lambda_pcom.
```

## s_bar

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 3585</sub>

```text
RER TREND (Dutch disease, 2026-06-25): the equilibrium real exchange rate appreciates with the permanent
commodity-price trend. I(1), cointegrated 1:1 (scaled) with pcom_bar; SS=0. Model sign: s up = DEPRECIATION,
so a permanent ToT rise (pcom_bar>0) gives a permanent APPRECIATION (s_bar<0). Enters ONLY the I(1)
export/import LEVEL targets (ln_x_eq/ln_m_*_eq) and the nominal FX e_level -- NEVER the stationary s_gap or any
growth equation (routing the I(1) trend into the stationary s_gap was the reverted attempt that blew up the
moments). The observed real RER read by the level targets is (s_bar + s_gap).
```

## b0_c

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 3618</sub>

```text
ECM speed on c*-c (re-transcribed 2026-07-03 to the CURRENT reproducible data chain, deep-review C2; was 0.1816 on the retired hand-built vintage -- see data/check_estimation_vintage.m + vintage_snapshots/)
```

## dln_y_star_m

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 3630</sub>

```text
dep_m = optional resource-depletion wedge (default 0). Distributed time-to-build Sum_j=4..16 w_ttbJ*dln_k_m(-j), Sum w=1.
PEER-B-ARCH (SUPERSEDED COMMENT, fixed 2026-07-03): dln_lambdaN sits INSIDE the (1-kappa_qk_m) bracket under the 2026-06-24 CRS spec; the mining lambdaN 1:1 passes via capital deepening (ib_m_hat + ln_Leff_cyc). kappa_qk_m is decreasing-returns to mining CAPITAL, not productivity.
POPULATION-SCALE FIX (2026-06-24): the productivity leg is EFFECTIVE LABOUR SUPPLY (dln_pop_bar + dln_lambdaN), not just
efficiency (dln_lambdaN). Mining's trend g_qm=g_y=g_prod+g_pop ALREADY grows with population at full weight, but the
population DEVIATION (eps_pop_bar) was not passed through (mining keyed off capital+lambdaN only) -> mining potential was
INERT to a permanent population change (+0.0 vs the g_pop-consistent +1.0). +dln_pop_bar restores the balanced-growth
scaling (PEER-B: industry labour grows with working-age population). dln_pop_bar==0 ex-population => BIT-IDENTICAL.
```

## dln_y_star_nmk

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 3665</sub>

```text
govt OWN-PRODUCTION leg (theta_g_nmk): raises non-market ACTUAL and POTENTIAL VA one-for-one, no gap.
+ nmk_trend = care-economy trend leaf. + kappa_qk_g*dln_k_g(-1) = public-capital -> public-services capacity (SS=0).
PEER-B-ARCH: NO non-market productivity (reverted). PEER-B govt VA = CoFC on public capital. + TREND-DRAG FIX (a):
the residual (1-theta_g_nmk-kappa_qk_g)=0.263 (non-govt-funded slice, e.g. private health/education) now tracks
AGGREGATE potential (dln_y_star) instead of the deterministic trend, so the whole sector scales with the economy
(non-market->~1:1 to a uniform productivity gain). Lagged -> predetermined, BK-safe; SS=0 deviation -> SS-neutral.
DEMAND-DETERMINED (2026-06-24): potential is now a PURE SUPPLY NORM (capacity). The govt-cost driver
theta_g_nmk*(dln_g-g_g) MOVED to the demand aggregate (dln_Q_nmk_dem). The aggregate-potential drag coefficient
absorbs theta_g_nmk's share: (1-theta_g_nmk-kappa_qk_g) -> (1-kappa_qk_g), which PRESERVES the g_y trend exactly
(the theta_g_nmk*g_y trend formerly from ln_G is recovered by the larger drag on ln_pot_trend) AND preserves
lambdaN-neutrality (~1:1; capacity tracks the economy via the drag + public capital). SS growth = g_y unchanged.
```

## dln_k_g

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 3677</sub>

```text
public-capital PIM + reporting leaf. Driver = govt-investment flow (dln_ig).
CORRECTED 2026-07-28: this comment previously read "ln_K_g feeds nothing live". That is false --
ln_QN_nmk reads kappa_qk_g*ln_K_g(-1) (see that equation), and ln_QN_nmk's employment leaf
ln_N_nmk feeds ln_n_level at share_n_nmk, which is explicitly NOT IRF-neutral. ln_K_g IS live.
```

## ln_QN_g

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 3688</sub>

```text
cumulated GDP-P contribution of the own-production G slice; subtracted from ln_QN inside c_hat
(tax-financed provision is not net private income)
INCOME-NETTING re-point (2026-06-24): subtract govt-FUNDED non-market production from private income (c_hat).
govt-consumption own-production leg w_gc*w_nm_g (= w_qn_nmk*theta_g_nmk exactly, UNCHANGED) + govt-investment leg
w_gi*n_gi (tax-financed too; was n_ib until Phase 1). Private demand legs (n_c consumption, n_x exports) are NOT netted (private income).
⚠ DEFECT FIXED 2026-08-05. Phase 1 (0c8943f7) split n_ib (BUSINESS GFCF, 0.021479) from n_gi
(GENERAL-GOVERNMENT GFCF, 0.019175) and rewrote the comment line above to say n_gi -- but left
THIS equation reading n_ib. Three of the four call sites moved (dln_Q_nmk_dem :~4663,
check_weight_closure.py check (b), gates/check_identities.m nmkclose); this one did not, so the
non-market demand accumulator and the non-market income netting disagreed about the same object
(the non-market VA generated by a dollar of government investment) by 12.0%. NOT report-only:
ln_QN_g feeds c_hat (:~3139) and the frozen PAC belief (:~3108), so it is a live behavioural leg.
```

## ln_N_m

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 3711</sub>

```text
EMPLOYMENT-PRDY-NET (2026-06-23): subtract dln_lambdaN from the output-growth driver so a labour-augmenting
productivity gain raises mining VA, NOT headcount (balanced growth / PEER-B; symmetric with the nm-market n_hat
fix). Mining potential loads ln_lambdaN at +1 [ln_QN_m], so netting dln_lambdaN at +1 leaves ln_N_m INVARIANT to a
pure lambdaN gain. dln_lambdaN==0 for non-lambdaN shocks => BIT-IDENTICAL; SS(dln_lambdaN)=0 => BGP/g_qm unchanged.
```

## ln_K_nm

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 3737</sub>

```text
=== CES PRODUCTION FUNCTION (non-mining market), level form ===========================
ln_QN_nm (potential VA) = the genuinely nonlinear CES, intensive/normalized form: ln q = (s/(s-1))*log[
a*k^((s-1)/s) + (1-a) ], k=K/N_eff. Normalized at k*=1 (ln_K_nm-ln_N_eff=0 at SS) so the local capital share
is exactly alpha_nm and the level pins to 0. ln_lambdaN, export-capacity and trend-NAIRU stay ADDITIVE (not K-L inputs).
ORDER-1 BIT-IDENTICAL: to first order this log-linearizes to alpha_nm*ln_K_nm + (1-alpha_nm)*ln_N_eff (the prior
share-weighted form); the CES curvature is a pure 2nd-order term, visible only under the nonlinear backward solve.
```

## alpha_prop_com

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 3760</sub>

```text
ToT income channel: commodity windfall -> domestic dividends -> household property income. Estimated on ABS 5206 household dividend income vs ABS 6457 commodity export price (data/estimate_prop_income_commodity.m): small + weakly identified (the AU foreign-ownership mute -- ~70% of mining profits leak abroad), sign-consistent with theory. On the HOUSEHOLD series so the foreign leakage is already netted. Tiny IRF effect; present for completeness + the commodity-bust income-recession scenario.
```

## ln_QN_nmk

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 3769</sub>

```text
LEVEL production function (non-market): govt own-production + public-capital capacity + the care-economy
residual; rest of the g_y trend via ln_pot_trend. = int(dln_y_star_nmk), bit-identical.
DEMAND-DETERMINED (2026-06-24): SUPPLY-NORM level (= int dln_y_star_nmk). theta_g_nmk*ln_G dropped (govt is now a
DEMAND leg); residual drag (1-theta_g_nmk-kappa_qk_g)->(1-kappa_qk_g). Trend preserved EXACTLY: the dropped
theta_g_nmk*ln_G trend (=theta_g_nmk*g_y) is recovered by the larger drag on ln_pot_trend, so ln_QN_nmk still
trends g_y and SS deviation stays 0. +kappa_qk_g*g_y still absorbs the ln_K_g(-1) lag-offset.
```

## c_share_sav

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 3779</sub>

```text
consumption share of GDI (1 - saving ratio; full 1959-2025 SA sample avg)  [SA re-pin 2026-07-10: was 0.88; estimate_sfc_saving_lite repaired (gs_masked) + income legs Trend->SA -> reproducible full-sample share]
```

## share_Qm_nom

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 3848</sub>

```text
=== NOMINAL P*Q OVERLAY (order-1 inert: bit-identical at order=1) ===============================
Endogenous nominal VA & trade SHARE DEVIATIONS: share_i = w_i*(nom_i - nom_GDP),
nom_i = (real volume) + (deflator level) in logs, nom_GDP = ln_Q + pQ_level. These report the FIRST-ORDER share
movement (how the nominal composition reweights when relative prices/volumes move). The LAGGED VA shares
feed piQ's reweighting correction -- a product of SS-zero deviations: identically zero at order=1
(production bit-identical), LIVE under the nonlinear backward solve (gates/check_nl.m).
UNITS: volume levels are FRACTION-class (log) -> x100 to pp; price levels are PERCENT-class -> already pp. So
each share-dev (pp) = 100*w_i*(vol_i - ln_Q) + w_i*(price_i - pQ_level).
```

## eps_lfpstar

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 3859</sub>

```text
trend-participation innovation (fraction) CALIBRATED to AU trend-participation volatility ~0.05pp/q (HP-trend of the 6202 participation rate moves ~0.04-0.06pp/q around its secular drift; /partrate~0.655 -> ~0.0008 log). Smoother than the NAIRU trend (eps_ustar 0.1pp) and the hours trend (eps_hstar 0.002). REFRESH: re-estimate from ABS 6202 with verified series labels + COVID-robust HP/Kalman trend (the in-repo 6202 labels are unverified per estimate_lfp_hours).
```

## eps_tot_perm

*parameter*

<sub>from `au_pac.mod` trailing comment, pre-split line 3883</sub>

```text
PERMANENT commodity-price TREND innovation (drives pcom_bar). std 0.05 (was 0.50 placeholder): a permanent ToT shift is RARE/small; the high commodity persistence is carried by the SLOW transitory reversion (lambda_pcom), not a large permanent shock. The bigger std over-injected I(1) variance into the real channels -> inflated the simulated moments (check_moments). Drives mining/fiscal/income (I(1), correct) + nominal deflators.
```

## pcm_f_level

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 3921</sub>

```text
=== FX-bearing price-level infrastructure ===
Permanent foreign-price / nominal-FX levels (backward accumulators off the gap manifold). Driven only by
eps_pcm_f / eps_e_perm (orthogonal to eps_i) + the transitory s_gap delta, so a monetary shock makes zero
permanent FX movement. Enter only deflator ECM targets, never a jumper/gap. Random-walk levels.
```

## p_fuel_usd_level

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 3955</sub>

```text
S3 FUEL SPLIT (2026-07-04 ECB-MC alignment Stage 4, comparison doc P5): the single commodity index was
BOTH the export price and the energy-IMPORT price -- an iron-ore boom mechanically raised AU's imported
fuel deflator 1:1. p_fuel is the import-side price: beta_fp pass-through of the commodity index
(ESTIMATED 0.9253, t=6.1, ABS 6457 ITPI imports SITC-3 series 6013004, 1982Q3-2026Q1; gate G4,
estimate_ecbmc_alignment_stage1) + an IDIOSYNCRATIC fuel shock eps_pfuel (resid std 11.42 %/q; refinery
margins, crude-vs-bulk composition). The export side (p_X_star_level) keeps p_oil_aud_level = the full
commodity index. FX leg in the estimation insignificant (b_fx t=-1.5) -> AUD conversion stays + e_level.
```

## dln_prod

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 3982</sub>

```text
CONSISTENCY FIX (2026-06-25): labour productivity grows 1:1 with the labour-augmenting (Harrod-neutral)
technology lambdaN. Was dln_lambdaN/(1-alpha_k) (historical -- alpha_k=0.45, param pruned 2026-07-25 D25-S2) -- the Cobb-Douglas-HICKS conversion, inconsistent with the
labour-augmenting CES (ln_QN_nm uses ln_N_eff+ln_lambdaN, output 1:1) -> it over-stated the wage/ULC/deflator
response to a lambdaN shock by 1/(1-alpha_k)~1.82x (alpha_k=0.45, retired). dln_lambdaN==0 for non-lambdaN shocks => BIT-IDENTICAL.
```

## u_gap

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 3991</sub>

```text
===== D27 NOTE (2026-07-23): 6 pv_*_aux AR(1) accumulators REMOVED here. They were read by NO behavioural
equation. Vestigial belief proxies superseded by the b_*-shadow companion + frozen h-vectors. All their
coefficients (rho_pQ_aux/rho_c_aux/rho_n_aux/rho_ih_aux/rho_ib_aux/rho_rKB_aux plus a_pQ_*/a_c_*/a_n_*/a_ih_*)
are SHARED with live equations and remain. Exclusive dead params (a_ib_y/a_ib_pi/a_ib_u/a_rKB_i) pruned. =====
```

## u_star_gap

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 4027</sub>

```text
trend-NAIRU: exogenous, stationary (rho_ustar<1) NAIRU-rate deviation (pp, SS=0). Enters EFFECTIVE LABOUR
SUPPLY via dln_emprate=-(Delta u_star_gap)/(100-u_star_ss) (-> employment/potential/capital); the wage-Phillips
NAIRU leg and the additive -kappa_unm potential shifter were both RETIRED (2026-06-24, NAIRU-IN-LABOUR-SUPPLY).
Exogenous -> not in the belief VAR (no regen); bit-identical for all non-eps_ustar shocks.
```

## dln_emprate

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 4034</sub>

```text
NAIRU-IN-LABOUR-SUPPLY (2026-06-24): growth of the employment-rate factor (1-u*) from a change in the NAIRU.
Effective labour supply = pop * partrate * hours * (1-u*); this is the d ln(1-u*) leg. Log-linearised about the
SS employment rate (1 - u_star_ss/100): d ln(1-u*) = -d(u*)/(1-u*)|_SS = -(Delta u_star_gap/100)/(1-u_star_ss/100)
= -(u_star_gap - u_star_gap(-1))/(100 - u_star_ss). The (100 - u_star_ss)=95.5 denominator is the SS employment-rate
base (a 1pp NAIRU cut is a +1.047% employment-rate rise, not +1%). Threaded into the labour-supply objects below so a
NAIRU change moves employment, the CES labour input (potential) and the investment target (capital), NOT just an
additive potential shifter (which gave the +0.77%/employment-flat decoupling). u_star_gap==0 => 0 => BIT-IDENTICAL ex-eps_ustar.
```

## dln_h_star

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 4044</sub>

```text
LABOUR-SUPPLY-TRENDS (2026-06-24, Tier H): growth of trend hours-per-worker. h_star_gap is a log-deviation
(fraction, SS=0), so this enters effective labour supply at coefficient 1 (no base correction). HOURS = INTENSIVE
margin: total hours = persons x hours/person, so it moves the labour INPUT (potential + capital) but NOT headcount
(ln_N_star) -> threaded into ln_N_eff/ln_Leff_cyc/sector potentials + the sector-emp NETTING, NOT dln_n_star_bar.
```

## dln_lfp_star

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 4051</sub>

```text
LABOUR-SUPPLY-TRENDS (2026-06-24, Tier P): growth of the trend participation rate. lfp_star_gap (NEW exogenous
trend, mirror u_star_gap/h_star_gap) is a log-deviation (fraction, SS=0) -> coefficient 1. PARTICIPATION = EXTENSIVE
margin: it changes the labour FORCE (persons), so it moves BOTH the labour input AND headcount -> threaded everywhere
dln_emprate is (incl. dln_n_star_bar). The CYCLICAL lfp_gap (discouraged-worker) is SEPARATE and stays (cf u_gap vs u_star_gap).
```

## u_meas_rep

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 4071</sub>

```text
report-only: participation-adjusted measured unemployment-rate gap (pp). Discouraged-worker withdrawal
(lfp_gap<0 in a downturn) lowers measured u below the heads-only -100*ln_n_level.
MEASUREMENT SHOCK (2026-07-28): eps_u_meas is the residual of this MEASUREMENT equation against the
ABS 6202 observable. It sits OUTSIDE the 100* bracket, so it is PERCENT/pp class (1.0 = 1 pp of
measured unemployment), matching u_meas_rep itself; a shock placed INSIDE the bracket would be
fraction class and silently 100x. u_meas_rep is a pure leaf -- no state, no equation, no lead and no
PAC/belief object reads it (verified: max|T(:,u_meas_rep)| = 0) -- so this shock is SPECTRUM-NEUTRAL:
it adds a column to R and leaves T, every eigenvalue and every other variable's IRF untouched.
PURPOSE: it gives residual-replay forecasting a dedicated instrument for measured unemployment, so
eps_n_nm no longer has to be driven to 19-39 s.d. to hit ABS 6202 (research/sessions_archive/session_2026-07-28/
A_measurement_shock.md). NB the residual it absorbs is MISFIT, not survey noise -- the ABS series
shows no identifiable quarterly-frequency measurement error (gamma1(diff) > 0).
```

## u_hat_bev

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 4086</sub>

```text
================= VACANCY / BEVERIDGE BLOCK =================
Labour-market vacancy layer bolted onto the all-gaps core. All objects are mean-zero gaps (SS=0),
backward-looking (REGIME=0/2 safe; recursive when the activation knobs = 0). Two variants share the
tightness / matching / convex-u objects; only the vacancy law and the employment-buffer differ.
```

## v_gap

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 4108</sub>

```text
(v2 PEER-A) VACANCIES = UNMET LABOUR DEMAND around v*: the shortfall of filled employment below the
  notional demand (the employment-ECM gap n_hat-ln_n_level). A contraction lowers desired employment
  n_hat below actual -> v_gap FALLS (right cyclical sign). This is PEER-A's "labour demand =
  employment + net vacancies" identity, in gap form. n_hat/ln_n_level are lag-determined -> BK-safe.
```

## ln_YEN

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 4264</sub>

```text
=== external position (trade balance + NFA-to-GDP) — MOSTLY reporting-only, NOT wholly: the
kappa_nfa=0 wealth/consumption leg is off, but nfa_gdp feeds the LIVE alpha_s_nfa FEER
stabiliser in s_gap (63.31% of the Q13 commodity-boom appreciation in REGIME=0, 78.09%/84.25%
in the forward regimes -- see the retraction note at nfa_reval, :1437, and nfa_gdp's own note
below, :3125) ===
NOMINAL-P*Q HUB: nominal = real LEVEL (log-class) + deflator/100. Deflators are PERCENT-class (=100xlog) so /100
bridges them to the log-class real legs -> each is a clean log-class nominal aggregate (x100 display = percent).
```

## inc_out_gap

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 4292</sub>

```text
PRIMARY-INCOME leg: foreign owners (~phi_fo of mining equity) receive the windfall as dividend outflows.
The CONSUMPTION/wealth leg of the external block is OFF (kappa_nfa=0: loading the slow-moving NIIP on
consumption would break gap-reversion). The block is NOT fully report-only: s_gap carries the live
-alpha_s_nfa*nfa_gdp(-1) FEER stabiliser (2026-07-03 comment fix, deep-review).
```

## nfa_bar

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 4302</sub>

```text
FEER RE-PLUMB (2026-07-04 close-out; closes the T9-surfaced seam): nfa_bar is the MODEL-CONSISTENT
permanent NIIP level implied by the commodity trend -- at the post-shock SS the permanent foreign-owner
outflow phi_fo*w_qn_m*pcom_bar is financed by the NIIP: nfa* = -(phi_fo*w_qn_m/theta_nfa)*pcom_bar.
The FEER stabiliser now reads the NIIP deviation NET of this level, so a permanent ToT shift no longer
drags a PERMANENT wedge into the stationary s_gap (which contradicted the ESTIMATED theta_rer_com
ToT-RER cointegration by delivering net permanent depreciation after a boom). pcom_bar==0 for every
shock except eps_tot_perm -> bit-identical elsewhere. Transitory NIIP cycles still stabilised.
DYNAMIC form (not the static jump -(phi_fo*w_qn_m/theta_nfa)*pcom_bar, which front-loaded the entire
future NIIP decline into a -10% transitional appreciation and flipped the ratified perm-ToT boom):
nfa_bar carries the SAME recursion the nfa_gdp law follows under the permanent outflow,
nfa_t = (1-theta_nfa)*nfa_{t-1} - phi_fo*w_qn_m*pcom_bar (+ transitory legs), so (nfa_gdp - nfa_bar)
nets the permanent component at EVERY horizon, converging to the same -(phi_fo*w_qn_m/theta_nfa)*pcom_bar SS.
```

## dln_x

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 4364</sub>

```text
resource-export split (decomposition; aggregate stays marginal): dln_x keeps the foreign-demand/RER ECM, then
is decomposed into resource (eta_xm*dln_Q_m) + non-resource by construction. CLAIM CORRECTED
2026-08-04: dln_x_res is NO LONGER reporting-only -- dln_Q_nm_dem and dln_Q_nmk_dem now carry
a w_x_res*(m_xres-m_xnr)*dln_x_res correction so the export demand leg is valued at
resource-vs-non-resource VA content instead of the total-export average. dln_x_nonres REMAINS
reporting-only and is deliberately NOT used: it mixes bases (dln_x is level-form with SS=g_x
while dln_x_res is deviation-form with SS=0, so dln_x_nonres has SS=g_x/(1-w_x_res)), which
broke the steady state on the first attempt. The live form is written in pure deviations --
m_xnr*(dln_x-g_x) + w_x_res*(m_xres-m_xnr)*dln_x_res -- which is SS-neutral by inspection
(both terms vanish at SS) and collapses to the old w_x*m_x*(dln_x-g_x) when m_xres==m_xnr.
```

<sub>from `au_pac.mod` block comment, pre-split line 4375</sub>

```text
STAGE G supply push (2026-08-04, full rationale at chi_xsup :~2103): resource volumes are
price-rationed, so the mining UTILISATION gap clears into export volumes immediately rather
than through this demand ECM. Written on the gap difference, so it is SS-neutral, cumulates
to zero, leaves ln_x_eq and the BGP untouched, and does not double-count the ln_QN_m capacity
leg the EC target already carries. chi_xsup = 0 reproduces the pre-Stage-G equation exactly.
```

## dln_x_res_cap

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 4388</sub>

```text
RESOURCE-EXPORT GROWTH IMPUTED FROM MINING CAPACITY (2026-08-04, register §1.-4 Task 3 cand. 1).
Identical in form to dln_x_res above but reading mining POTENTIAL ln_QN_m instead of mining
OUTPUT ln_Q_m. Since ln_Q_m == ln_QN_m + q_m_gap (:2883), the two differ by exactly the mining
output GAP.

⚠ THIS WAS BUILT TO BE CHEAPER ON THE JUMPER ROOT AND IT IS NOT. It was introduced on the
hypothesis -- recorded at :1853 and in SPEC.md §4c -- that the export split's HYBRID BK failure
came from yhat_nm_dem acquiring a read of q_m_gap through dln_Q_m. Measured: driving the
correction off capacity instead gives max|eig| = 1.089225, IDENTICAL to the mining-output form
to six decimals, and zeroing the correction term outright (eta_xm = 0) gives the same figure to
NINE decimals. The correction term costs exactly nothing either way; the displacement is
entirely the m_xnr re-loading of dln_x. Full argument and both measurements at :1853.

IT IS KEPT ANYWAY, on economics rather than stability. The correction exists to keep the export
leg's AVERAGE VA content right when resource and non-resource exports move apart, and the
channel that actually moves them apart is ln_x_eq's w_x_res*ln_QN_m leg (:3531) -- mining
CAPACITY, which is also what Check H (a) closure is built on. The mining-GAP part of the old
driver did no work for it: mining GVA is 0.0000 at every horizon under eps_i (SPEC.md §1).
So capacity is the right driver; it is simply not, as hoped, a cheaper one.

b_xres = 0 (§5.44, price-rationed resource supply) so the s_gap leg is inert; it is carried here
only to keep the two definitions textually parallel.

⚠ TWO CLAIMS ABOVE ARE NOW STALE AND ARE CORRECTED HERE RATHER THAN LEFT STANDING.
(i) "CURRENTLY MULTIPLIED BY ZERO" was true only while the export content split was disabled.
    The split LANDED on 2026-08-04 (m_xres = 0.161535840387), so the correction coefficient
    (m_xres - m_xnr) is now nonzero and this variable is numerically live.
(ii) "capacity is the right driver" was correct FOR THE MODEL IT WAS MEASURED ON, where total
    exports did not respond to mining output at all, so the mining-gap part of the driver
    genuinely did no work. Stage G (chi_xsup, :~2103) makes total exports respond to the
    mining utilisation gap, and once they do, routing that response at capacity-only content
    is wrong: the extra exports ARE resource exports and must be valued at resource content.
    Hence dln_x_res_use below, which is capacity-only at chi_xsup=0 and equals dln_x_res
    EXACTLY at chi_xsup=1 (since dln_x_res - dln_x_res_cap == eta_xm*(q_m_gap - q_m_gap(-1))).
    The reversal is conditioned on the channel, not a change of mind about the measurement.
```

## dln_x_ag_cap

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 4433</sub>

```text
STAGE I: the FARM-export flow. Same construction as dln_x_res_use -- written on the ag
utilisation GAP, so it is SS-neutral, cumulates to zero, and leaves ln_x_eq and the BGP alone.
STAGE N: farm CAPACITY flow -- the exact mirror of dln_x_res_cap. SS=0 (dln_y_star_ag
carries drift g_y, which is subtracted here exactly as dln_x_res_cap subtracts g_qm).
```

## iad_ne

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 4448</sub>

```text
Non-energy IAD (import-weighted absorption of demand). Mining capex is routed on its OWN import content
(omega_m_imp) rather than the generic dln_ib coefficient: strip it from the generic dln_ib term and route
the sole mining channel via omega_m_imp*w_ib_m*dln_ib_m. NB the previous wording here ("Mining capex is
import-heavy") is FALSE on the compiled parameters: omega_m_imp = 0.174 < w_iad_ne_ib = 0.276, so holding
total dln_ib fixed a shift toward mining LOWERS iad by w_ib_m*(0.174-0.276) = -0.02142 per 1%. Corroborated
on AU data: omega_m_imp = 0.174 sits BELOW the AU private-GFCF import content 0.2263 (ABS 5209 I-O, derived
2026-08-03). (A rise in dln_ib_m with non-mining unchanged still raises iad by +omega_m_imp*w_ib_m = +0.0365
-- the netting is CORRECT; the falsified claim is the RELATIVE content.) The generic coefficient is read as
the NON-MINING content, which is what wp1044 measures (France's I_B is essentially all non-mining) and what
this strip-and-route structure asserts. omega_m_imp itself is CALIBRATED with no reproducing artefact and is
load-bearing at :1727 (phi_mcapex_dom), so it must not be rescaled here.
AUDIT 2026-08-04, research/model_build/accounting_identities/w_iad_audit_2026-08-03/IAD_AUDIT_v2.md sec 2.4.
```

## iad

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 4461</sub>

```text
CONSUMPTION LEG SPLIT rent/non-rent 2026-08-04 (derivation and disclosure at :1898): the marginal
consumption dollar is a NON-RENT dollar and is 1.2179x as import-intensive as the average, so the
average weight w_iad_ne_c under-responds on impact. The average is preserved exactly by the derived
residual q_iad_crent, so N_iad_ne and the long-run uniform elasticity are unchanged.
EXPORT LEG SPLIT resource/non-resource 2026-08-04 (Stage G, derivation at q_iad_xnr): identical
structure and identical justification on the export side -- a resource export dollar carries
leak_xres = 0.0798 of imports against a non-resource 0.2651, so the average weight over-imports a
resource-driven export change by ~2.1x. q_iad_xres is a DERIVED residual, so the average, N_iad_ne
and the long-run uniform elasticity are again all exactly unchanged.
⚠ THE "CURRENTLY MULTIPLIED BY ZERO / DEFERRED at q_iad_xnr = 1" NOTE THAT STOOD HERE WAS
FALSE AND IS RETIRED (2026-08-05). The export import split LANDED later on 2026-08-04:
q_iad_xnr = 1.705474 and q_iad_xres = 0.337714, so (q_iad_xres - q_iad_xnr) is emphatically
not zero. The note was correct when written and was not updated when the literal was.

⚠ KNOWN ASYMMETRY, DISCLOSED NOT FIXED (2026-08-05 review). Stage I split the export VA content
THREE ways (resource / agriculture / other, via m_xag / n_xag in dln_Q_nm_dem / dln_Q_nmk_dem)
but the import side here is still TWO-way: there is no q_iad_xag, so a farm export rides the
NON-RESOURCE marginal rate. That charges a farm-export dollar an implied import content of
~0.4118 against the I-O's measured leak_xag = 0.164257 -- a ~2.5x over-charge on the leg Stages
I and N move. It inflates the import drag on every farm supply shock.
NOT FIXED HERE, deliberately: q_iad_* is an AVERAGE-PRESERVING ratio set, so adding a third leg
means re-deriving q_iad_xres against a three-way normalisation AND re-solving the chi_iad_x
fixed point that was calibrated on the two-way one. That is a calibration change, not a defect
fix, and it must not ride inside a correction commit -- the same rule the b1_m_e sign defect is
held to at :~1250. OWED, with the required identity being
    s_xres*q_iad_xres + s_xag*q_iad_xag + s_xoth*q_iad_xoth == 1.

⚠⚠ THIS IS NOW THE BINDING OPEN ITEM, not a tidy-up, and it is HARDER than a missing literal.
(i) IT IS LOAD-BEARING, measured. The 2026-08-05 iv_ag netting (:~2091) removes the farm
    double count and leaves eps_ag at -11.4% instead of 0.0%; that entire residual is this
    over-charge (required netting 11.9% of the farm VA move against the 23.3% the I-O content
    implies; the 0.239-per-export-dollar gap matches this leg's 0.412-vs-0.164 over-charge to
    within 0.01). The two defects were cancelling; one is now fixed and this one is exposed.
(ii) A SINGLE RATIO CANNOT BE RIGHT. The q_iad_* calibration derives each leg's "need" as the
    content imports must absorb = 1 - (routed VA content). For farm exports that is 0.663 under
    a DEMAND shock (ln_Q_ag is exogenous, so agriculture VA genuinely does not respond and the
    imports must stand in for it) and ~0.164 under a SUPPLY shock (Stages M/N route the ag
    content to inventories and exports, so the imports must not). One parameter, two required
    values. Stages M and N are what broke the premise that unrouted VA can be proxied by
    imports; the same objection applies to the mining rows once Stage O routes them.
So the fix is not "add q_iad_xag" -- it is a decision about whether the iad blocks should be
re-derived on ROUTED-VA-AWARE needs now that three sectors are routed. Principal's call.
```

## iad_e

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 4505</sub>

```text
Energy IAD (strip mining capex; mining capex is capital equipment asserted to have no energy-good import
content -- documentation/_provenance/paper_redraft/4-8-trade.md:61). Because there is no add-back, the
energy content of business investment this equation carries is w_iad_e_ib*w_ib*(1-w_ib_m), i.e. wp1044's
0.007 is read as the NON-MINING content (which is what France measures), NOT as an AU aggregate to be
restated. That reading is deliberate, matches the non-energy twin's :3313 structure, is the RULE adopted
at IAD_AUDIT_v2.md sec 2.4, and it fixes N_iad_e = 0.0209289.
```

<sub>from `au_pac.mod` block comment, pre-split line 4512</sub>

```text
CONSUMPTION LEG SPLIT rent/non-rent 2026-08-04: the SAME ratio pair as the non-energy twin above.
Moving one twin only is what the :1953 audit forbids (it shifts composition between the twins); the
ratio is disclosed at :1898 as assuming rent's energy-import share equals its total-import share,
there being no AU energy x rent/non-rent I-O split in the repo to do better.
EXPORT LEG SPLIT resource/non-resource 2026-08-04: likewise the SAME ratio pair as the non-energy
twin, for the same reason -- moving one twin only shifts composition between them, which that audit
forbids. The energy-twin application assumes resource exports' energy-import share equals their
total-import share; disclosed, no AU energy x resource/non-resource I-O split exists in the repo.
```

## ln_m_ne_eq

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 4532</sub>

```text
S2-IMPORTS FINAL FORM (2026-07-04 close-out; revises the same-day Stage-5 (p_M-p_C) form): the raw
relative-price level (p_M_ne_level - p_C_level) is NOMINAL-CONTAMINATED -- under a permanent NOMINAL
depreciation (eps_e_perm, the model's purely-nominal FX component: it enters e_level but NOT s_bar/s_gap)
p_M_ne passes the shock through fully while p_C is ~(1-omega_pc) anchored to the belief-anchored domestic
VA price (which passes only theta_rer/(b0_pQ+theta_rer) ~ 2.5%), so the wedge -- and import VOLUMES --
shift PERMANENTLY on a nominal shock. Architecture-consistent split instead:
  (i)  RER (s_bar + s_gap) = the REAL competitiveness object (LR switching; Dutch disease; C1 bridge);
  (ii) + gamma_m_pne*(p_M_ne_level - p_M_ne_star_level)/100 = the deflator's OWN EC RESIDUAL -- stationary
       SS=0 under ALL shocks by construction -- carrying the TRANSITORY un-passed-through import-price
       component (expenditure switching from eps_pm_ne et al. survives; eps_e_perm neutrality restored).
```

## pi_c

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 4599</sub>

```text
Consumer deflator (FR-BDF Eq-80 ECM): core consumer-price inflation = the fast-pass-through composite
(contemporaneous non-mining-MARKET VA inflation + non-market-PUBLIC price pi_g, blended at the core-HFCE weights
+ the non-energy import leg pi_m_ne) PLUS a lagged price-LEVEL error-correction b_ECM_pc*(p_C_star - p_C). The
level anchor pins the consumer-price LEVEL so the forward VA-price PAC jumper can't leave it indeterminate under
full MCE -> serves all three regimes. SS-exact (the legs sum to pi_ss_au; the EC term = 0 at SS).
```

## yhat_dom

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 4651</sub>

```text
FISCAL I-O ROUTING: the non-own-production share of G (1-w_nm_g) drives the belief-proxy non-mining-MARKET gap;
the own-production share lands in non-market POTENTIAL (dln_y_star_nmk), not a market demand gap. Feeds the
yhat_nm damped proxy, whose only remaining live readers post-re-point (2026-08-02, §1.-4) are the frozen h_pac
belief expectations — behavioural readers are on yhat_nm_dem. Govt enters three aggregates at three distinct
weights — not interchangeable.
```

## iv_stock

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 4658</sub>

```text
GDP-E = GDP-P reconciliation diagnostic (report-only). yhat_E = expenditure gap accumulator; sd_gap = its
discrepancy vs the production yhat_au.
INVENTORIES: cyclical STOCK/GDP (iv_stock) builds procyclically (psi_iv) and error-corrects to trend (lambda_iv);
the FLOW that enters GDP (iv_gap = the stock change) has NO permanent GDP level effect (cumulative flow = 0 as the
stock reverts). yhat_dom/yhat_E carry the (iv_gap-iv_gap(-1)) form but feed only belief/report-only (no double count).
```

## iv_ag

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 4667</sub>

```text
STAGE M: the farm inventory position. EXPENDITURE SIDE ONLY -- see the chi_ivag note.
NETTED 2026-08-05: the farm gap LESS the agriculture VA the farm-export door already took
(chi_xag*eta_xag*w_x*w_x_ag_val of gross exports, of which ag_xag_c is agriculture VA).
Without the subtraction the harvest was booked twice on the expenditure side. Coefficient
0.021300 - 0.004957 = 0.016344, an effective unsold share of 76.7% against the 76.6% that
probe_ag_disposition.m measured independently. ag_xag_c = 0 restores the pre-netting form.
```

## iv_m

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 4675</sub>

```text
STAGE O: the mining inventory position -- the exact mirror. EXPENDITURE SIDE ONLY, residual by
construction (the resource-export door is netted inside the coefficient, so the export leg and
this leg cannot both book the same tonne). Coefficient 0.118000 - 0.094784 = 0.023216, i.e. the
19.7% of mining VA that is sold domestically and has no channel in this model. Reads q_m_gap
(stationary) NOT capacity -- see the chi_ivm note for why the permanent margin stays open.
```

## ln_Q_div

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 4757</sub>

```text
=== BOTTOM-UP DIVISIA DIAGNOSTIC — gross-expenditure residual, report-only ====
ln_Q_div = the FREE gross-expenditure Divisia level: DELIBERATELY LEFT UNCHANGED by the 2026-08-04 Stage A
mirror, so it remains the pure sum of final demand and yhat_div-yhat_au remains the honest un-reconciled
wedge diagnostic. It is therefore NO LONGER "ln_Q_E minus its EC anchors" -- ln_Q_E now also carries
cap_rec_E, so setting theta_E=0 does NOT make the two character-identical (that equivalence, and the
sd_gap_decomp.m M7 argument built on it, held only before Stage A). yhat_div =
ln_Q_div - ln_QN. Report-only. yhat_div does NOT match the production gap yhat_au: a gross-vs-VA basis wedge
(the expenditure Divisia cannot see supply-driven VA -- eps_q/eps_nmk enter market/non-market VA with no
expenditure counterpart; mining reads foreign activity only and ag is weather; dwellings DOES carry a lagged
beta_dw_c demand feed, so "demand-blind" is true of mining and ag, not of dwellings). sd_gap is bounded BY
theta_E, not intrinsically: yhat_div-yhat_au is the FREE wedge that ln_Q_div never error-corrects -- measured
std 5.60 vs the filtered 2.07 (2.7x), with variance-ratio evidence pointing I(1)-ward. Keeping the two measures
un-reconciled is AUSPAC's deliberate choice (PEER-B instead averages them, 2/3 E + 1/3 P, freezing discrepancies).
Attribution by leg and by shock: diagnostics/sd_gap_decomp_report.txt.
```

## dln_Q_nm_dem

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 4791</sub>

```text
============================ MARKET-DEMAND RESIDUAL GAP (live) ============================
yhat_nm_dem below FEEDS yhat_au, hence headline ln_Q. m_i = MARKET VA content per $; no -w_m import leg
(netted inside m_i), no iv_gap, govt at m_g. De-drifted (each leg minus g_*) => SS=0. The business-investment
leg uses NON-MINING investment (strips the mining-capex level contribution) PLUS a domestic-content spillover
add-back: C4 (2026-07-11, audit Finding 4) -- +phi_mcapex_dom*w_ib_m*dln_ib_m routes the DOMESTIC-CONTENT
share of mining capex growth to non-mining-market suppliers (construction/engineering services), instead of
netting the whole mining-investment demand contribution to zero. phi_mcapex_dom < m_ib by construction (see
param block), so the add-back is strictly smaller than the w_ib*m_ib*w_ib_m*dln_ib_m subtraction it partially
offsets -- no double-count, and the `iad` import leg (omega_m_imp*w_ib_m*dln_ib_m) is untouched. dln_ib_m's
own SS=0 (:3740-area steady_state_model), so this add-back is automatically SS-neutral (no re-derivation of
the analytic SS block needed). phi_mcapex_dom=0 reproduces the pre-C4 equation bit-identically.
dln_ib_m~0 under eps_i => monetary bit-identical either way.
```

## yhat_nm_dem

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 4810</sub>

```text
The realized DEMAND-DETERMINED market output gap: VA-content demand level minus potential contribution
(kappa_mqc=0). SS=0. LIVE: the market term of yhat_au; read by the pQ/n behavioural equations (levels)
and the ib accelerator (lagged change); theta_dem error-corrects the accumulator on its lag.
RENAMED from yhat_nm_resid 2026-08-02 (register §1.-4): "resid" wrongly suggested an allocation
leftover — it is the sector's identity output gap (demand = capacity only in the long run, via
theta_dem + component ECs). Pre-2026-08-02 history and docs use the old name.
```

## tilt_cst

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 4818</sub>

```text
============ OPTION 0a DIVISION SATELLITE (report-only, feeds nothing live) ============
I-O linkages scoping 2026-07-23: attribution of the market gap to construction / goods / market-services
via the division rows o_d_k of the io_bridge (build_io_division_rows.m). Each division gap is its nominal
VA share s_div_d of the aggregate market gap PLUS a stationary composition "tilt" that accumulates how the
division's demand mix (o_d_k legs) deviates from the market average (s_div_d x the aggregate demand legs).
The aggregate demand-leg sum is recovered from the live equation as dln_Q_nm_dem - w_qn_nm*g_qnm
+ theta_dem*yhat_nm_dem(-1) (i.e. :3174 stripped of its EC term and BGP offset), so no leg is restated.
EXACT ADDING-UP BY CONSTRUCTION: sum_d o_d_k = m_k and sum_d s_div_d = 1 (svc = residual params), so
sum_d tilt_d obeys tilt = (1-theta_dem)*tilt(-1) => identically 0, and sum_d yhat_d_rep == yhat_nm_dem.
The trap var yhat_sat_sum_rep prints that identity (~0 to machine precision in every IRF/simulation).
C4 mining-capex spillover allocated proportional to investment content (o_d_ib/m_ib); eps_q, kappa_mqc
and potential terms inherit proportionally through s_div_d*yhat_nm_dem. No leads, AR(1-theta_dem)
tilts => no BK surface change; nothing reads these vars.
```

## dln_Q_nmk_dem

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 4855</sub>

```text
===================== DEMAND-DETERMINED NON-MARKET (PEER-A HUC) =====================
Mirror of the market dln_Q_nm_dem/yhat_nm_dem machinery with non-market VA contents n_i. Output is the I-O
demand aggregate (private health/edu C + govt C + govt I + intl-edu X), error-correcting to the supply norm
ln_QN_nmk. n_i derived in build_io_bridge.py; n_g = w_nm_g (govt own-production leg). De-drifted (each leg minus
g_*) => SS=0; BGP offset +w_qn_nmk*g_y so the level trends with w_qn_nmk*ln_QN_nmk and yhat_nmk_dem stays SS=0.
```

## rw_gap

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 4870</sub>

```text
F11 (2026-07-04 industry-PAC audit): product-wage norm deflated by piQ_dom (ex-mining domestic VA price),
NOT the mining-inclusive GDP deflator piQ -- a commodity boom raised piQ, mechanically depressed rw_gap and
pushed ECONOMY-WIDE wages toward a mining export price neither households consume nor non-mining firms
receive (and double-dipped against the deliberate kappa_spill mining-wage channel). SS-neutral swap
(piQ_dom trends at pi_ss_au like piQ). Same ex-mining doctrine as uc_k/CPI.
```

## ln_rw_level

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 4878</sub>

```text
H1 (2026-07-04): cumulated real-product-wage level relative to productivity = the model's labour-share
deviation (percent-class, SS=0). Backward accumulator, BK-safe in all regimes. Anchored by the
-lambda_rw_lvl leg in pi_w (and dents labour demand via a_n_rw in n_hat) -> STATIONARY, closing the
I(1)-labour-share defect. NOT a belief-companion state (documented seam, c_hat wealth/income-leg
precedent :~1846); promote to a companion state (E4 pattern) if lambda_rw_lvl is ever raised to the
estimated 0.111.
```

## tau_G

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 4933</sub>

```text
Transfers: automatic stabiliser (-0.05*yhat_au) + debt-stabilising rule +kappa_debt*(w_G(-1)-w_G_ss).
Negative feedback (debt rising lowers tau_G -> b_G rises -> w_G recovers); lagged.
S9 COMMENT FIX (2026-07-04): NO LONGER reporting-only -- tau_G feeds b_G -> w_G -> cp_gap -> i_10y
(live since the W5 sovereign-premium wiring; strengthened by F7 rev_res_gap and the F7b units fix).
```

## b_F

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 4940</sub>

```text
F7b UNITS FIX (2026-07-04 industry-PAC audit): the four (i_X - ss)*w_X_ss debt-service legs were PERCENT-class
rates on fraction-class balances (~100x overweight; live via cp_gap since W5). /100 = percent->fraction bridge
(M4 pattern). phi_db/phi_df rescaled x100 in step so the IMPOSED ECB premium elasticities keep their intended
per-pp strength; net effect: rate-driven premium ~unchanged, REAL/fiscal-driven balances (spending, cyclical
revenue, rev_res_gap) now carry their honest weight -- a commodity boom RAISES w_G (was: service cost swamped it).
```

## b_G

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 4948</sub>

```text
F7 (2026-07-04 industry-PAC audit): + rev_res_gap/100 routes the resource CIT/royalty windfall into the LIVE
budget balance (/100 = percent->fraction bridge, M4 pattern). Closes the reporting-only gap: a commodity boom now
improves b_G -> w_G -> (i) sovereign premium cp_gap falls -> i_10y falls (live), (ii) the debt rule lifts tau_G.
Counterparty is b_ROW (correct: rents/royalties are paid out of the largely foreign-owned mining surplus).
The DISCRETIONARY spend-out (boom-era tax cuts, tr_H top-ups) stays unmodelled: it needs a behavioral
parameter with no AU estimation basis here -- documented deferral, not an omission.
```

## tau_stamp_gap

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 5024</sub>

```text
OTC carve-out (Option A): stamp-duty rate gap = a PURE POLICY lever (no automatic-stabiliser term, unlike
GST/PAYG/CIT). Real OTC rides on dwelling investment, iotc = xriotc*ln_IH (PEER-A template; xriotc=0.32).
REPORTING-ONLY here -> feeds nothing -> BIT-IDENTICAL. Option B routes tau_stamp_gap into the house-price
user cost (capitalisation): higher stamp duty -> lower house price -> lower housing wealth -> consumption.
```

## to_gap

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 5031</sub>

```text
C1 (2026-06-25) HOUSING TURNOVER: transactions rise with house-price MOMENTUM (a_to_ph*dln_ph), fall with the policy
rate (a_to_r, affordability), and FALL with stamp duty (a_to_stamp*tau_stamp_gap = the AU LOCK-IN effect). Mean-reverting
(rho_to<1) -> BK-safe. Unifies the two transaction-cost lines: turnover drives BOTH new mortgage lending (-> d2y_gap via
a_d2y_to) AND ownership-transfer costs (OTC). So stamp duty -> lower turnover -> {less OTC, less new debt}, one drop.
```

## d2y_gap

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 5038</sub>

```text
LEVERAGE (Option A + C2 re-architecture): new mortgage debt comes from TRANSACTIONS, so the debt-to-income gap now
builds PRIMARILY via housing TURNOVER (a_d2y_to*to_gap) -- the direct price->leverage shortcut (kappa_d2y_ph*ph_gap)
is RETIRED (C2): prices reach leverage only through turnover (price momentum -> more transactions -> more new lending).
This is more realistic (leverage builds DURING the price rise via high turnover, then plateaus) and matches the weak/
detrend-fragile direct price->leverage estimate (estimate_leverage_d2y.m, LR=0.28, insig under HP). kappa_d2y_ph now
unused (kept for the OTC/dwelling-ratio provenance). Mean-reverting -> BK-safe. NB leverage-LEVEL->DSR is ORDER-1; the
leverage x rate INTERACTION ("debt amplifies the bust") is ORDER-2 -> vanishes at the production order=1 solve.
```

## fwstock_gap

*equation*

<sub>from `au_pac.mod` block comment, pre-split line 5075</sub>

```text
FINANCIAL-wealth STOCK gap (equities/super/deposits): revaluation dynamics (alpha_fw_i<0 = financial wealth
FALLS with rates, the wealth channel of monetary policy; dominant at business-cycle frequency) + a small
household SAVING inflow omega_sav*s_H_gap(-1) (the slow secular accumulation, not the cyclical driver).
Reverts at root rho_fw<1 -> reversion-safe. Enters consumption via the composite wealth_gap (kappa_fw).
```

## lfp_star_gap

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 5133</sub>

```text
exogenous TREND participation-rate (log-deviation, SS=0; mirror u_star_gap/h_star_gap). NEW (2026-06-24, Tier P):
the structural/secular participation trend (ageing, female participation), distinct from the CYCLICAL lfp_gap
(discouraged-worker). Feeds effective labour supply via dln_lfp_star. Stationary (rho_lfpstar<1); set =1 for a
permanent participation-trend scenario. Bit-identical for all non-eps_lfpstar shocks.
```

## a_pQ_w

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 5615</sub>

```text
--- CPI Phillips / deflator channel: RETIRED BLOCK (2026-07-03 Tier-3 label). alpha_pc/kappa_pi/lambda_pi
PRUNED (2026-07-10 review FIX 3; the belief-vintage record lives in the *_belief twins). alpha_pc_lag/
beta_pc_m/gamma_oil below have ZERO live equation uses -- the live CPI is the component/ECM system
(pi_c/pi_au) and only the *_belief twins are live. Kept declared for the belief-vintage record. ---
```

## rho_pQ_aux

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 5625</sub>

```text
====================================================================
Auxiliary (belief-target) regression parameters: the *_hat ECM-target
processes (piQ_hat/c_hat/ib_hat/ih_hat/n_hat/yh_ratio_hat/rKB_hat).
Feed the PAC eqs via the b0_**(*_hat(-1)-level(-1)) ECM term + the
h_pac_*_var_*_hat_lag_1 policy-function coefficient.
====================================================================
```

## rho_c_aux

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 5653</sub>

```text
Consumption PAC auxiliary
structural target (PIH): desired consumption tracks PERMANENT INCOME minus REAL user cost.
A2 ADOPTION STAGE 2 (2026-08-01): PURE-COINTEGRATION STRUCTURE — rho_c_aux 0.581 -> 0, every leg loading
rescaled by 1/(1-0.581)=2.3866 so the LONG-RUN content is preserved leg-by-leg (LR loading a_x/(1-rho)
unchanged); c_hat is now a static structural cointegrating combination (ECB-MC OCOR form) instead of a
smoothed AR(1) aux. Tested: BK PASS all metrics, supply closure preserved, monetary yhat_au peak
-0.389 vs -0.369 (~5% deeper; research/model_build/expectations_pac/A2_pac_targets_2026-08-01, evidence/v_e1c_struct_results.txt).
The old rho_c_aux=0.581 was an ESTIMATED smoothing persistence; replacing it with imposed structure is a
disclosed deviation under the impose-theory-targets policy (register entry, A2 adoption program).
kappa_c_gn RE-MINTED and h_pac_c REGENERATED at rho_c_aux=0 the same day (Tier-3 legs A/B coherent).
```

## beta_cl

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 5674</sub>

```text
H2 VERDICT (2026-07-04 ECB-MC alignment Stage 3, gate G2 FAIL): the ECB-MC-style wealth-LEVEL
anchor (net worth/income ratio in the consumption target) is DATA-REJECTED for AU:
NW/GDP is I(1) upward-trending in-sample (ADF -0.24, financial deepening) and the dln_c
level loading is nil (t=0.31; estimate_ecbmc_alignment_stage1 G2). The REVERTING wealth_gap
design is therefore ratified, not a gap-model defect. Permanent wealth re-levels reaching
consumption would require the ratio to cointegrate with income -- it does not (yet).
```

## w_cpi_food

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 5698</sub>

```text
====================================================================
HICP-style headline-decomposition reporting block (identity-preserving, zero feedback):
  pi_au = w_food*pi_au_food + w_energy*pi_au_energy + (rest)*pi_au_core
  pi_au = w_trad*pi_au_trad + (1-w_trad)*pi_au_nontrad
====================================================================
```

## rho_nt

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 5721</sub>

```text
in the labour-trend block (DW=2.6, OLS SE 0.063 valid; calibrated 0.95 sat ~6 SEs away).
NOTE: level effect of a unit eps_pop_bar shock falls 1/(1-rho): 20x -> 2.26x; pop pins re-derived.
rho_ustar/rho_lfpstar/rho_hstar NOT promoted: B10's ~0.99 estimates are double-HP
near-tautological (AR on HP-trend, DW~0.02) -- calibration audit only, not DGP identification.
```

## a_to_r

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 5751</sub>

```text
CALIBRATED CONSERVATIVE, quantified 2026-07-24 against the only verified AU reform-episode
estimate: Davidoff & Leigh (2013) find elasticity -0.3 (1yr) / -0.6 (3yr sustained) wrt the
DUTY AMOUNT. Model LR = -a_to_stamp*0.01/(1-rho_to) = -6.0%/pp, i.e. elasticity -0.21..-0.24
at an average effective rate r=3.5-4% -- BELOW D&L (-7.5..-8.6%/pp at 1yr, -15..-17%/pp
sustained). Matching D&L's 3yr figure would need a_to_stamp ~3.8-4.3, so any future revision
points UP, not down. B11's "cut to 0.75-1.0" rested on a unit-conversion error (it read D&L's
10% PROPORTIONAL duty rise as a percentage-POINT rate rise) and is WITHDRAWN.
Formal estimation still needs exogenous rate variation (state reform-episode IV).
```

## alpha_wtH_tau

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 5776</sub>

```text
for LABOUR income (higher u -> income BELOW trend; countercyclicality belongs
to the TRANSFER leg alpha_tr_u); estimate individually insignificant at NW
in the presence of yhat -- no promotable value, so the channel is zeroed
rather than kept wrong-signed. Cycle enters via alpha_wtH_y.
```

## kappa_c_gn

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 5811</sub>

```text
Consumption growth-neutrality correction (minted): dimensionless, applies directly to (dln_y_star-g_y) with no /100.
RE-SPLICED 2026-07-11 (C5b, AUDIT_FINDINGS.md Finding 5 / item iii): the 2026-06-20 literal below (0.0607862979381021)
was minted from a stale aux_consumption_dd.mod that missed the 2026-07-03 b0_c re-pin (0.2307->0.2006). Regenerated
at current pins (b0_c=0.2006, rho_c_aux=0.581, b1_c=0.01, beta_pac=0.98) via
`matlab -sd dynare/aux -batch "regen_kappa_c_gn"` -- see aux/regen_kappa_c_gn.m / aux/kappa_c_gn_regen.txt for
full provenance. New value +18.3% vs the stale literal; check_pac_restrictions now 17/17 (was 16/17).
```

## b0_ib

*parameter*

<sub>from `au_pac.mod` block comment, pre-split line 5819</sub>

```text
====================================================================
BI block: imported calibration. AU business investment data structurally rejects the strict PAC restriction
(free PV(dq) comes out ~-5 not structural +1; R^2<0). AU mining-cycle dynamics enter via the VAR / trade shocks.
====================================================================
```

## shocks;

*section*

<sub>from `au_pac.mod` block comment, pre-split line 5829</sub>

```text
0.69 has NO reproducing artefact in the tracked corpus (provenance audit 2026-07-30 class);
the tracked Delta(df) growth-gap regressions are INSIGNIFICANT (beta_3 t=-0.26 aggregate /
t=-0.58 nm, data/pac_blocks/results_business_inv*.txt, "wp1044 Option-1 calibration
justified"), and the 2026-08-02 level-gap re-run is too (t=-0.14) — AU data identifies no
SR accelerator on either regressor. Since 2026-08-02 it multiplies the lagged CHANGE of the
realized identity gap ((yhat_nm_dem(-1)-yhat_nm_dem(-2))/w_qn_nm) — the ECB-BASE
theta·Δy(-1) form, matching the Δ(df) specification it was originally fit on (the
2026-07-04..2026-08-02 applications to the yhat_nm level and briefly the resid level were
the documented mismatch).
omega_ib and sigma_ces assigned above.
```

<sub>from `au_pac.mod` block comment, pre-split line 5987</sub>

```text
MEASUREMENT ERROR on the 10 observables: the smoother is under-determined (many shocks vs 10 observables), so
without ME it inflates the smoothed structural shocks to fit every wiggle. ME (largest on the filtered/synthetic
observables) absorbs that residual variance. ME lives in M_.H -> ignored by stoch_simul, so OPS=0 stays
byte-identical. NB: ME only partly tames the inflation -- a clean decomposition needs full-system estimation.
```

## eps_q

*variable*

<sub>from `au_pac.mod` block comment, pre-split line 5842</sub>

```text
============================ SHOCK-STD UNITS DOCTRINE =============================
Two-class system:
  PERCENT/q  : rates, inflation, price growth (i_*, pi_*, tp, spreads, dln_pcom) — display x1.
  FRACTION   : real-quantity log-deviations & growth deviations (yhat_*, q_m_gap, dln_c/ib/ih/x/m/g/n
               deviations, s_gap, ph_gap, ln_*-levels) — display x100.
Estimation works in PERCENT; estimated residual stds entering FRACTION-class equations are converted /100 below.
CAVEAT: cross-class couplings estimated percent-on-percent (b2_c, kappa_pi, sigma_q, okun_coeff, ...) are
implicitly ~100x stronger than literal OLS — that IS the published transmission; native fraction re-estimation
of the remainder is the eventual clean-up (sigma_q: IV/SVAR found INFEASIBLE in-repo 2026-07-25, value KEPT and
reclassified IMPOSED -- see its calibration comment; B13 Phase 3 CLOSED). kappa_w is the mirror case
(fraction input -> percent output), re-scaled to apply the empirical wage-slack slope.
UPDATE (2026-07-25, B13 Phase 1): the two Taylor-rule seams are now NATIVE — beta_u=0.644 and
beta_u_belief=0.099 carry EXPLICIT 100* bridges in their equations (bit-identical re-expression of the old
implicit x100 literals 64.4/9.90). kappa_pi_belief=5.1182 deliberately stays implicit-x100 (frozen companion
vintage, guard-pinned — see its comment at the calibration).
================================================================================================
eps_i/eps_pi PERCENT-class; eps_q enters the live fraction-class demand bracket + shadow belief — converted /100.
```

## eps_ih

*variable*

<sub>from `au_pac.mod` block comment, pre-split line 5879</sub>

```text
BASIS: innovation s.d. of the replay residual of the u_meas_rep
equation against the ABS-6202-derived observable, estimated AT
rho_af=0.90 -- the SAME estimator forecast_shock_scale.m mode
'replay_af' applies to every controlled shock. Level s.d. is
4.8063 pp but the residual has AR(1)=0.9992, so its level s.d. is a
window-length artefact, not a scale (forecast_shock_scale.m note).
[C3 2026-07-28: these two figures previously read 4.95 / 0.9993,
which matched no run; corrected to the measured values in
A_measurement_shock.md Sec.3. The .mod comment is the durable
artefact and must carry the measured number.]
NOT ABS survey error: the local-level estimator on ABS 6202
returns sigma_meas=0 (gamma1(diff)=+0.054>0, 193q) -- there is no
identifiable quarterly-frequency survey noise. See
research/sessions_archive/session_2026-07-28/A_measurement_shock.md Sec.4.
```

## shock_groups(name=ops);

*section*

<sub>from `au_pac.mod` block comment, pre-split line 6003</sub>

```text
SHOCK GROUPS for an interpretable decomposition (group totals are well-defined even where within-group
identification is not). The belief-VAR duplicate shocks (eps_var_*) are left OUT to avoid double-counting.

COVERAGE COMPLETED 2026-07-28 (principal-authorised). A generated coverage assert in
forecast/run_ops_layer.m -- which now PARSES this block instead of duplicating it -- showed 16 of the
93 declared shocks belonged to no group. Seven were the deliberate eps_var_* exclusion above; the other
NINE were simple omissions and are added below, each placed by the equation it actually enters:
  eps_d2y     :3691  d2y_gap    household leverage gap            -> Financial
  eps_dep     :3772  i_dep      deposit rate                      -> Financial
  eps_dep_inc :3702  dep_inc_gap deposit income                   -> Financial
  eps_uc_tr   :3768  uc_trend   user-cost-of-capital trend        -> Financial
  eps_stamp   :3674  tau_stamp_gap stamp-duty RATE  (a tax)       -> Fiscal
  eps_tau_prop:3759  tau_prop_gap  property-tax RATE (a tax)      -> Fiscal
  eps_to      :3681  to_gap     housing turnover VOLUME (a quantity, not a rate) -> Private demand
  eps_pfuel   :2839  p_fuel_usd_level world USD fuel price, cointegrated with dln_pcom -> Commodity/mining
  eps_v       Beveridge vacancy posting; follows the block convention that every labour
             innovation except eps_n_nm sits in Supply/prices -> Supply/prices
eps_v is declared under @#if BEVERIDGE >= 1, so its group entry carries the SAME guard -- without it a
BEVERIDGE=0 build would reference an undeclared shock.

⚠ GROUP SUM STILL DOES NOT EQUAL THE TOTAL, AND THAT IS BY DESIGN, NOT A REMAINING GAP: the seven
eps_var_* belief-VAR duplicates are excluded on purpose (first paragraph above) yet DO contribute to the
decomposition, so groups + eps_var_* + init/residual = the smoothed series. Do not "fix" the residual by
folding eps_var_* into a group; that reintroduces the double-count this exclusion exists to prevent.
```

## 'Measurement'      = eps_u_meas;

*section*

<sub>from `au_pac.mod` block comment, pre-split line 6039</sub>

```text
MEASUREMENT (2026-07-28): residuals of REPORT-ONLY measurement equations. Kept OUT of every
structural group on purpose -- eps_u_meas moves no state (u_meas_rep is a leaf), so its
contribution to any decomposed variable is identically zero except for u_meas_rep itself.
Putting it in 'Private demand' (where eps_n_nm's measurement duty used to send it) would
attribute measured-unemployment surprises to private demand, which is the defect this fixes.
```


---

## chi_gnmk

*parameter*

<sub>authored for STAGE P, 2026-08-05 — not lifted from `au_pac.mod`</sub>

```text
===== STAGE P (2026-08-05): the GOVERNMENT-CONSUMPTION COMPOSITION TARGET =====

THE DEFECT, and it was the only PERMANENT one in the top five. Ranked by absolute wedge
(demand_va_wedge_table_report.txt), eps_nt sat third at 0.1738pp. Unlike eps_q and eps_nmk --
one-quarter impact spikes -- eps_nt's wedge GREW monotonically with the horizon and was still
0.1582pp at h=200. Anatomy at h=200: non-market VA +0.3111pp of GDP, total final demand
+0.1301pp. A permanent 1.68% rise in non-market output that NOBODY BUYS.

THE CAUSE. nmk_trend (the care-economy AR(1)) raises dln_y_star_nmk -> ln_nmk_resid ->
ln_QN_nmk, and ln_Q_nmk = ln_QN_nmk + yhat_nmk_dem/w_qn_nmk, so non-market VA follows potential
one-for-one. On the expenditure side the counterpart is government consumption -- but
ln_QN_g_target cumulated dln_y_star, AGGREGATE potential, which rises by only w_qn_nmk = 0.1849
times the care trend. Government consumption therefore rose 0.28% against a 1.68% rise in the
output it buys. The remaining 83% was delivered by the theta_dem_nmk reconciliation EC, i.e. by
the drain rather than by anybody's spending. That is exactly the G4 group the sd_gap
decomposition had already measured as having the LOWEST shut-off of any structural group.

WHY THE COUNTERPART IS DEFINITIONAL, not behavioural. Non-market output is valued at the cost
of its inputs and is PURCHASED, in the accounts, as government final consumption expenditure
(and as household spending on private health/education). Government buys
(w_gc*w_nm_g + w_gi*n_gi)/w_qn_nmk = 62.8% of it. If the care economy expands, government
consumption expands: this is Stage A/E's "the model already knows the spending happened and
simply has not named it", not Stage G's "a line here would paper over a missing channel".

THE RULE. ln_QN_gc_target cumulates non-market potential growth instead of aggregate potential:

    ln_QN_gc_target = ln_QN_gc_target(-1)
                    + (chi_gnmk*dln_y_star_nmk + (1-chi_gnmk)*dln_y_star + (g_g - g_y))

WHY THE WEIGHT IS ONE, and it is arithmetic rather than taste. Government CONSUMPTION buys
w_gc*w_nm_g/w_qn_nmk = 0.11542/0.1849 = 62.4% of non-market output (government consumption AND
investment together buy 62.8%; the 0.4pp difference is dln_ig's slice, which is deliberately not
re-pointed -- see SCOPE). Holding that purchase share CONSTANT while non-market output grows by
tau requires w_gc*w_nm_g*d(ln_G) = w_gc*w_nm_g*tau, i.e. d(ln_G) = tau EXACTLY. Government's
purchase volume grows at the same RATE as the output it buys, which is what a constant share
MEANS -- the weights cancel, so no free parameter is introduced and none can be tuned.

G/Y IS PRESERVED, and this is the test that the rule is a composition statement and not a level
one. Both legs have SS = g_y, so the target's drift is g_g either way. For a UNIFORM potential
shock dln_y_star_nmk tracks dln_y_star at weight (1-kappa_qk_g) = 0.892 plus government capital,
so government still follows aggregate potential ~1:1. The two rules differ ONLY for COMPOSITION
shocks -- which is the entire point, and why eps_g is unmoved (0.0422 -> 0.0422).

SCOPE, DELIBERATELY NARROW. dln_ig is NOT re-pointed and keeps reading ln_QN_g_target. Public
GFCF is construction: its non-market content n_gi = 0.0192 is negligible, so it delivers
essentially no non-market VA either way, and routing it through non-market potential would add
demand whose VA counterpart is market VA -- which theta_dem drains, opening a NEW permanent
wedge. Content-consistency, not convenience, decides which reader moves.

MEASURED (demand_va_wedge_table, 1 s.d., REGIME=0):
    eps_nt      0.1738 -> 0.0310   (-82.2%)      eps_y_nmk  0.0094 -> 0.0028  (-70.2%)
    total |D|   2.9636 -> 2.8116   (-5.1%)       non-mkt VA group 0.3373 -> 0.1569 (-53%)
Largest side-effect anywhere in the 86-shock table: +0.0013 (eps_gprod), a GE spillover.
eps_nt does not merely shrink -- it changes CHARACTER, from a permanent shortfall (-0.1582 at
h=200) to a small transitory overshoot (+0.0310), because the demand now arrives instead of
being manufactured by the EC.

WHAT REMAINS OPEN, and it is quantified rather than waved at. Households buy the other 37.2% of
non-market output (private health, private education, aged care). The model has no composition
channel in consumption -- C is one aggregate -- so that share is still delivered by the EC. This
is the same class of open item as Stage N's "consumption 43.7%, no farm->consumption channel at
all". It is the residual 0.0310, and it is REPORTED, not hidden.

NO COMPARATOR CONFLICT. ECB-BASE and FR-BDF have one GDP (the expenditure identity) and no
non-market VA block, so the problem cannot arise there; peer AU models carry government
consumption as exogenous policy. No family member has a government rule keyed to aggregate
potential ALONGSIDE a separately-trending non-market sector, so nothing is being moved away
from -- the defect is one AUSPAC's own architecture creates and must therefore settle itself.

DISABLE SWITCH: chi_gnmk = 0 collapses ln_QN_gc_target onto ln_QN_g_target and reproduces the
pre-Stage-P model BIT-IDENTICALLY.
```

## ln_QN_gc_target

*equation*

<sub>authored for STAGE P, 2026-08-05</sub>

```text
Government-CONSUMPTION EC target (trending I(1), LT_Y deflator group, SS = 0 in deviation).
Split out of ln_QN_g_target, which now serves dln_ig ALONE. Full rationale at chi_gnmk.
The two targets are numerically identical at chi_gnmk = 0.
```

---

## chi_inc_norm

*parameter*

<sub>authored for STAGE R, 2026-08-05 — not lifted from `au_pac.mod`</sub>

```text
===== STAGE R (2026-08-05): the c_hat INCOME-BASE NORMALISATION =====

THE DEFECT IS A UNITS ERROR, and it was costing 19.9% of the consumption response to EVERY
permanent shock. c_hat is the permanent-income consumption TARGET and is compared with
ln_c_level in diff(ln_c_level) = b0_c*(c_hat(-1) - ln_c_level(-1)) + ..., so it must be
d log(C), which on a balanced path is d log(D) for D = domestic private income. But its base

    ln_QN_cyc - ln_QN_g - phi_fo*w_qn_m*ln_QN_m_cyc

is built entirely from GDP-LOG CONTRIBUTIONS -- share-weighted sector log deviations. It
therefore measures dD/Y, not dD/D. The two differ by the factor Y/D, and

    D/Y = 1 - (w_gc*w_nm_g + w_gi*n_gi) - phi_fo*w_qn_m = 0.8012   =>   Y/D = 1.2481

so the consumption target moved 0.80 for every 1.00 it should have moved.

THE FALSIFIER IS BALANCED GROWTH, not the wedge metric, and this is what makes it a defect
rather than a calibration preference. Under a permanent +1% global-productivity shock
(eps_gprod, measured at h=400):

    BEFORE:  GVA +1.0943%   consumption +0.8460%   =>  C/Y falls 0.2483pp FOREVER
    AFTER:   GVA +1.0944%   consumption +1.0604%   =>  C/Y falls 0.0340pp

No model on a balanced growth path may permanently move the consumption share in response to a
permanent productivity gain. The residual -0.034 is not error: mining potential rose 1.000%
against aggregate 1.094%, so the correctly-deducted foreign-owned slice grew less than
proportionally and domestic income really does rise a shade more than GDP.

IT ALSO MAKES a_c_y = 1 TRUE. That parameter is labelled "unit permanent-income elasticity"
and is IMPOSED (rho_c_aux = 0, a_c_y = 1.0 exactly -- never estimated, so the 1.2481 was never
absorbed into a fitted coefficient). Before this change the effective elasticity with respect
to domestic income was 0.8012, and the label was wrong.

⚠ A CLAIM MADE EARLIER IN THIS SESSION IS WITHDRAWN. The first reading was that the two
netting terms were themselves mis-specified -- level subtractions where share-preserving ones
were required. That is FALSE for both and the composition is right as written: ln_QN_cyc
already CONTAINS w_qn_m*ln_QN_m_cyc, so subtracting phi_fo*w_qn_m*ln_QN_m_cyc leaves exactly
(1-phi_fo)*w_qn_m*ln_QN_m_cyc -- which is precisely the form the belief companion uses
independently at aux_consumption.mod:221, `(1-phi_fo)*w_qn_m*q_m_gap`. Two constructions
reached the same share form by different routes. The defect is ONLY the missing Y/D scale, and
the fix is ONE derived constant rather than a re-derivation of either netting.

THE DIVISOR IS DERIVED, NEVER TYPED, and is exactly one minus what the numerator subtracts:
    s_inc_dom  = 1 - (w_gc*w_nm_g + w_gi*n_gi) - phi_fo*w_qn_m
    norm_c_inc = chi_inc_norm*s_inc_dom + (1-chi_inc_norm)      == 1 exactly at chi_inc_norm=0
so numerator and denominator cannot drift apart under a weight re-basing. SS-safe: every base
term is 0 at SS, so 0/0.8012 = 0.
⚠ ORDERING TRAP, hit once while building this: the assignment MUST sit AFTER phi_fo's, because
an unassigned Dynare parameter is NaN, not 0 -- s_inc_dom came out NaN and the model silently
failed to solve with only a "parameters have no value" warning.

THE BELIEF COUPLING IS INERT, which is why this was tractable. The same base appears inside
pac_expectation_pac_c as (c_hat(-1) - base(-1)), and its coefficient
h_pac_c_var_c_hat_lag_1 is 0.0000000000000000 EXACTLY -- the whole term is multiplied by zero.
Both sites were changed anyway so that F9's "matches the c_hat base" invariant stays textually
true, but nothing propagates through the frozen h_pac vectors and no regen is required.
Confirmed: Tier-3 Leg A returns an EMPTY diff after this change.

MEASURED (demand_va_wedge_table, 1 s.d., REGIME=0; vs the pre-Stage-P baseline):
    eps_gprod      0.1302 -> 0.0402  (-69.1%)     eps_lambdaN_LR 0.0147 -> 0.0066  (-55.1%)
    eps_pop_bar    0.0169 -> 0.0085  (-49.7%)     eps_y_nmk      0.0094 -> 0.0026  (-72.3%)
    eps_g          0.0422 -> 0.0400  ( -5.2%)
    PERMANENT group  0.2333 -> 0.1209 pp  (-48%)  -- the class this was aimed at, halved.
    total |D|        2.8116 -> 2.7603
⚠ THE TOTAL MOVES LITTLE AND THAT IS HONEST. Six hump shocks worsen by +0.003..+0.006
(eps_m_ne, eps_pcom, eps_ustp, eps_wdr, eps_i, eps_cn) because consumption now responds more
to everything, so its transitory overshoot is larger too. The case for this change is the
balanced-growth violation, NOT the ranked total -- if the total were the criterion it would be
a marginal call.

TWO CONSEQUENCES A READER MUST KNOW.
 (1) EVERY FISCAL CROWDING-OUT CHANNEL STRENGTHENS BY 1.2481x. The ln_QN_g netting is scaled
     by the same constant, so tax-financed government provision now subtracts 1.25x as much
     from private permanent income. That is the same arithmetic and is correct if the
     normalisation is, but it is a real change to the fiscal transmission and is NOT separately
     evidenced against AU multiplier estimates. Worth a probe.
 (2) IT MOVED THE HYBRID JUMPER ROOT and required a re-pin: 1.090163 -> 1.090201, +3.80e-05
     absolute = +0.0035% of level, 9.3% of the §1.-4 band. bk_ok held throughout
     (n_exp == nsfwrd == 3). Expected: c_hat feeds diff(ln_c_level), the largest demand
     accumulator.

DISABLE SWITCH: chi_inc_norm = 0 sets norm_c_inc == 1 and reproduces the pre-Stage-R model
BIT-IDENTICALLY.
```

## s_inc_dom

*parameter*

<sub>authored for STAGE R, 2026-08-05</sub>

```text
DERIVED steady-state domestic private income share of GDP: 1 minus tax-financed government
output (w_gc*w_nm_g + w_gi*n_gi) minus the foreign-owned mining slice (phi_fo*w_qn_m) = 0.8012.
Exactly one minus what the c_hat base subtracts, so the two cannot drift apart. Full rationale
at chi_inc_norm. Do not type a literal.
```


---

# Lift of 2026-08-12

Narrative that re-accumulated in `dynare/au_pac.mod`, `dynare/aux/*.mod`, `dynare/gates/` and `dynare/pins/` after the 2026-08-05 split, lifted on the same contract: **the code says WHAT a thing is, this file says WHY.**

The code is byte-identical across the lift — 6,534 code lines over 28 files, asserted line by line against a pre-lift copy, and the full guard battery re-run.

Sections are keyed by the name the passage is ABOUT (its own stated subject where it names one, else the construct it sat above), so `grep` finds it from either side. New anchors are `##`; additions to an anchor this file already had are `###` under it.

Same truth taxonomy as the rest of this file: **model state below is never authoritative** — use `python3 dynare/aux/model_facts.py <name>`. Measurements are pointers to their artefacts. Rulings defer to `research/open project issues.md`.

## alpha_s_rlong

*block. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L3560.*

★★ R1 (2026-08-11, register 1.-35): the alpha_s_rlong leg reads the EH long rate NET OF THE
SOVEREIGN PREMIUM -- "-cp_gap(-1)". Applied to BOTH branches (this one and PVMODE_iuip==1
below); the defect is not branch-specific and leaving one branch reading the premium would
MINT the branch asymmetry M7 existed to remove. SS-neutral: cp_gap_ss = 0 (:4605), so the
-i_ss-tp_ss constant is unchanged and i_10y_eh_ss = i_ss+tp_ss still holds exactly.

WHY. UIP with a country premium is i_dom = i_for + E[ds] + rho: a fall in rho lowers the
domestic rate AND APPRECIATES the currency, because less compensation is required to hold the
asset. Reading i_10y_eh (= pv_i + tp + cp_gap + eps_10y) made the leg treat a RISK-PREMIUM
COMPRESSION identically to an EXPECTED-POLICY decline -- opposite FX implications. Measured
consequence: a permanent ToT boom improved the fiscal stocks (w_G +0.006242, b_G +0.000085),
compressed cp_gap by 5.0bp annualised, and thereby DEPRECIATED the AUD. Backwards.

SCOPE -- what this does NOT do. It removes cp_gap and nothing else. eps_10y stays in the leg:
only cp_gap was diagnosed, and dropping the long-rate shock too would be a second, unargued
change riding along. Algebraically the leg now reads pv_i + tp + eps_10y. No coefficient
moved, no parameter added, no units bridge; alpha_s_rlong is untouched at 0.02.

PRECEDENT, not novelty: on 2026-08-08 the FX/UIP reader was deliberately re-pointed from
i_10y to i_10y_eh to keep the counter-cyclical gap premia (chi_i10y_u, chi_i10y_pv) out of the
exchange-rate loop -- see [name='i_10y_eh'] and 5.20. That removed TWO of the three premia and
left the third. This is the same ruling carried to completion.

EVIDENCE: research/blocks/trade_fx/sgap_wedge_2026-08-11/FINDINGS.md; harnesses
diagnostics/m7_sgap_wedge.m and m7_rlong_trace.m (leg decomposition closes to 9.3e-17).
The wedge it targets is register 1.-35's, and note what that attribution REFUTED: the wedge is
NOT the branch's 1/(1-rho_s) gain -- both FORWARD regimes, which carry no rho_s term at all,
left a wedge of the same order and the OPPOSITE sign (HYBRID -0.0925%, full-MCE -0.0462%
against REGIME=0's +0.0854%), and alpha_s_pi / alpha_s_uip / beta_s_tot each contributed
EXACTLY ZERO to it.

★★ M7 FIX-A LANDED 2026-08-11 (principal sign-off obtained; open since 2026-07-26). The
(1 - rho_s) factor sits on the NFA/FEER leg of THIS branch only. WHY: rho_s = 0.775 on
s_gap(-1) turns every flow coefficient in this branch into a 1/(1-rho_s) = 4.444x LONG-RUN
level elasticity, while the PVMODE_iuip==1 branch below carries no such accumulation. The
same alpha_s_nfa = 0.002 therefore delivered 0.889 pp of RER per pp-of-GDP of NIIP here
against 0.200 there. Nobody selected 0.889; it is the quotient of two independently
calibrated numbers. alpha_s_nfa is conceived as a FEER LEVEL elasticity, which is what the
forward branch delivers. Effective alpha_s_nfa_eff = 0.002*(1-0.775) = 0.00045.

⚠ WHY THIS LEG AND NOT THE WHOLE BRANCH — MEASURED 2026-08-11, and the general correction was
TESTED AND REJECTED. The 4.444x is branch-level in the algebra but only bites on legs whose
DRIVER is regime-invariant. pv_i_uip is not: it is the belief-VAR PV here and a
model-consistent PV there, so its leg is already compensated. Wrapping the WHOLE branch in
(1-rho_s) collapses the monetary impact appreciation to -0.1083% against -0.3183% (HYBRID)
and -0.6859% (full-MCE) -- 3-6x too SMALL, i.e. it breaks monetary transmission -- and barely
moves the phase ratio (0.999 -> 0.828 vs FIX-A's 0.449). Of the regime-INVARIANT legs,
beta_s_tot is closed by M6 on a REGIME=0 TOTAL-response sweep (do not re-litigate), which
leaves this one. research/blocks/trade_fx/bop_netlending_2026-08-11/M7_DEEP_DIVE.md.

EVIDENCE, and note what it is NOT: there is NO surviving empirical comparator for this
quantity, on either object. The commodity->RER comparators were withdrawn or reject the
incumbent AND FIX-A's own target (5.33, 5.36); the monetary->RER comparator was built
2026-08-11 and is MUTE (smallest resolvable phase-ratio difference ~1.6 against a total
three-regime model spread of 0.86). The ground is INTERNAL CONSISTENCY, measured: this one
line moves REGIME=0 from outlier to INSIDE the forward-regime range on all three objects --
phase ratio 0.9993 -> 0.4493 (HYBRID 0.6232, full-MCE 0.1423); commodity peak -4.2309% ->
-1.5250% (HYBRID -1.0542%, full-MCE -0.9438%), i.e. 4.01-4.48x the forward regimes -> 1.45-1.62x;
and the monetary impact appreciation DEEPENS -0.5609% -> -0.6286%, toward full-MCE's -0.6859%,
so transmission improves rather than degrades. Forward regimes bit-identical (this branch is
excised by the preprocessor there) -- verified, not predicted. max|eig| 1.000000000 unchanged.

### alpha_s_nfa — branch asymmetry, lifted 2026-08-12

*block. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L3627.*

SCOPE OF THE "BY DESIGN" CLAIM -- CORRECTED 2026-07-30: the statement previously here -- that the absence of rho_s makes the same coefficient deliver a smaller CUMULATIVE response "by design (Q13 +0.148pp here vs REGIME=0's +0.891pp)" -- is true of the beta_s_tot COMMODITY leg and of that leg only (M6_diagnosis.md §5.3, whose three supporting reasons are each beta_s_tot-specific: that leg's own "sweep the TOTAL, not the leg" rule; the commodity->FX comparator overshoot; and the fact that M6 was fixing an impact-SIGN defect). It does NOT extend to the alpha_s_nfa FEER leg and must not be read as ratifying branch asymmetry in general. The two legs differ in kind: pcom_gap is a stationary transitory gap, so there the branch difference is a difference in response profile; nfa_gdp(-1)-nfa_bar(-1) is a near-I(1) stock, so there the branch difference is a difference in the long-run LEVEL gain -- alpha_s_nfa/(1-rho_s) = 0.889 pp of RER per pp-of-GDP of NIIP in the PVMODE_iuip==0 branch versus alpha_s_nfa = 0.200 pp/pp here. Nobody selected 0.889; it is the quotient of two independently-calibrated numbers, and alpha_s_nfa=0.002 was never swept (research/sessions_archive/session_2026-07-27/B_m7_feer.md). That asymmetry is an OPEN QUESTION, not a design, and nothing in this comment bears on M7 FIX-A, which edits only the PVMODE_iuip==0 branch (excised here by the preprocessor) and adds rho_s nowhere. See research/blocks/trade_fx/m6_2026-07-26/M6_diagnosis.md for the M6 derivation and gate re-verification, and research/sessions_archive/session_2026-07-30/A_3141_claim_audit.md for the re-measurement.

## CPI_BOUND

*parameter. Lifted 2026-08-12 from `dynare/gates/check_bk.m` pre-lift L586.*

NOMINAL-block plausibility bounds (peer-grounded): the deepest peer CPI response is ~0.45 pp p.a.
(RBA Beckers VAR) = ~0.11 %/q; a 100bp shock moving quarterly CPI > 0.15 %/q (~0.6 pp p.a.) or wage
> 0.5 %/q is implausibly deep (see research/MONETARY_PRICE_IRF_COMPARISON). Passes all sensible
regimes (baseline + D6-MCE CPI ~0.03, wage ~0.08); catches the D6 backward-regime over-amplification.

## EIG_DRIFT_TOL

*parameter. Lifted 2026-08-12 from `dynare/gates/check_bk.m` pre-lift L478.*

R2 RE-PINNED 2026-08-11e (C2, theta_nfa 0.05 -> 0.025 PAIRED with alpha_s_nfa 0.002 -> 0.000844):
1.089419134 -> 1.089515857, drift +8.88e-05 relative (8.9x the 1e-5 budget), and UPWARD this time.
Determinacy holds throughout (n_exp == nsfwrd = 3); R1 unmoved, not re-pinned; tolerance NOT widened.
★ THIS DRIFT IS EXPLAINED BEFORE IT IS ACCEPTED, by an independently measured eigenvector rather
than by inference: fx_root_probe.m read this root's composition and found nfa_gdp loading 0.32 on
it. A change to the NFA block's own decay MUST therefore move it, and the sign is the expected one
(a slower stock -- theta_eff 0.0433 -> 0.0183 -- lengthens the FX/traded-price root). The move is
9.7e-05 in ABSOLUTE terms on a root of 1.0895, and the determinacy margin is essentially unchanged
(39.2% -> 38.7% consumed). research/blocks/trade_fx/theta_nfa_scoping_2026-08-11/.
R2 RE-PINNED 2026-08-11d (W6, XM-T2/T3): 1.090589715 -> 1.089419134, drift -1.07e-03, the largest
of the five and again DOWNWARD. Determinacy holds (n_exp == nsfwrd = 3); R1 unmoved (+3.33e-07),
not re-pinned; tolerances NOT widened. ★ THIS ONE IS NO LONGER A MYSTERY. fx_root_probe.m
(2026-08-11) read the EIGENVECTOR of this root: it loads on p_Qm_level (1.000), pv_i_uip (0.729),
e_level / pcm_aud_level / p_oil_aud_level / p_fuel_aud_level (0.666 each) and the import/export
deflator chain (0.38-0.56) -- i.e. it is the FX-LEVEL AND TRADED-PRICE root, with pv_i_uip as its
forward leg. Note s_gap ranks only 71st (loading 0.013), so it is NOT 'the s_gap root'. XM-T2/T3
re-points the trade targets at (pcm_aud_level - pQ_level_nm), which is exactly that chain, so a
larger displacement here is EXPECTED rather than alarming. Sensitivity confirms it: a +1%
perturbation moves |root| by -1.07e-02 for beta_uip against +3.5e-05 for alpha_s_uip, -1.5e-06 for
lambda_ppp, +3.4e-10 for kappa_w and +1.1e-15 for rho_s. beta_uip OWNS this root by three orders of
magnitude -- which is why the deferred beta_uip question is also the determinacy question.
R2 RE-PINNED 2026-08-11c (W4c, lambda_ppp 0.0709 -> 0.0937 on the BIS panel): 1.090631304 ->
1.090589715, drift -3.81e-05 against a 1e-05 tolerance. Same signature as the 08-11b re-pin below
and the same adjudication: determinacy holds (n_exp == nsfwrd = 3), and the root moved DOWN again,
i.e. FURTHER from the boundary -- a faster FX-side anchor is stabilising, not destabilising, which
is the direction theory predicts. R1 (full-MCE) unmoved at 2.221311789 (drift -1.61e-07), NOT
re-pinned. Tolerance NOT widened. ⚠ This is the FOURTH consecutive re-pin caused by an FX-block
change (R1/cp_gap, R-B, now W4c); the clustering noted below is now a pattern, and the R2 root is
evidently the FX jumper's. Worth a scoped look before the next FX edit rather than after.
R2 RE-PINNED 2026-08-11b (R-B, the FX-side PPP anchor -- register 1.-32's ruling owed, answered):
1.090896954 -> 1.090631304, drift -2.44e-04 against a 1e-05 tolerance, i.e. 24x budget. DETERMINACY
HOLDS (bk_ok: n_exp == nsfwrd = 3) and the root moved DOWN -- FURTHER from the boundary, not nearer;
the HYBRID determinacy margin reads 39.2% consumed, 14.05% of level left. Cause: PPPANCHOR adds a
lagged error-correction on e_level, which feeds pcm_aud_level -> import prices -> the nominal block,
and in HYBRID the financial jumpers are forward while the real side is VAR, so that loop re-prices
the R2 root. ⚠ The MECHANISM is inferred; what is MEASURED is the displacement and that R1 is
untouched. R1 (full-MCE) UNCHANGED at 2.221311789 -- measured drift +1.21e-08, inside tolerance, so
NOT re-pinned (same convention as the 2026-08-11 entry). This is the third consecutive re-pin whose
cause is an FX-block change; that clustering is itself worth watching. EIG_DRIFT_TOL NOT widened.
[superseded] previous pin note: 1.090946524 -> 1.090896954, drift -4.54e-05 against a 1e-05
tolerance. DETERMINACY HOLDS THROUGHOUT (bk_ok: n_exp == nsfwrd = 3); the jumper root MOVED, it
did not cross. Cause: R1 removes cp_gap from the alpha_s_rlong leg, which changes the FX jumper's
own feedback loop in the forward branch. R1 (full-MCE) is UNCHANGED at 2.221311789 -- measured
drift +5.94e-07, inside tolerance, so it is NOT re-pinned. EIG_DRIFT_TOL was not widened.

## EIG_PIN

*parameter. Lifted 2026-08-12 from `dynare/gates/check_bk.m` pre-lift L81.*

============================================================================================
THE EIGENVALUE CHECK WAS SPLIT INTO TWO SEPARATE JOBS (2026-08-04, adjudicated by the principal
on the evidence in research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/ROOT_DISPLACEMENT_RULING.md).

WHAT WAS WRONG. A single derived band, eig_band = max(1./disc)*(1+eps_hr), was doing two
unrelated jobs at once:
(J1) DETERMINACY -- is the model saddle-path stable?
(J2) DRIFT DETECTION -- did a change move the jumper root when it should not have?
J1 was already covered, separately and better, by bk_ok (#explosive == #jumpers), which this
file's own comment has always called "the real determinacy test". So the band added nothing to
J1 while its tightness was the whole of its value for J2 -- and every adjudicated structural
change ate into that tightness, forcing eps_hr up 1e-3 -> 1.5e-3 -> 1.9e-3 within a single day.
A tripwire that must be loosened every time it fires stops being a tripwire.

MEASURED, not assumed: determinacy holds far beyond any root this model has ever produced.
RE-MEASURED 2026-08-07 at the current vintage (gates/determinacy_boundary_report.txt --
TRACKED, stamped with the .mod sha1, regenerated by
research/model_build/expectations_pac/determinacy_boundary_2026-08-07/measure_det_boundary.m): the export-content ray was
overdriven to lambda=512 with n_exp == nsfwrd HOLDING at every point, reaching
max|eig| = 1.2075 (+10.8% of level). The boundary is BEYOND that; 1.2075 is the
verified-determinate point. This supersedes the 2026-08-04 figure 1.1183, which (a) was a
lambda=64 still-HOLDS stop, i.e. a lower bound mislabelled as a boundary, and (b) lived
solely in the untracked ROOT_DISPLACEMENT_RULING.md. Both provenance defects recorded at
register §1.-7 are hereby fixed: the number now has a tracked home and a re-run recipe.
⚠ Standing caveat (in the report itself too): this is a ONE-RAY probe. It verifies
determinacy AT the swept points; a different perturbation direction could in principle break
earlier. bk_ok remains the gate; the margin line below is advisory context, and the
DET_BOUNDARY constant should follow the tracked report whenever it is re-measured.

WHAT REPLACES IT.
(J1) bk_ok, UNCHANGED below. Plus irf_ok, which catches any blow-up that somehow kept the
explosive count intact (|yhat|<2%, |s_gap|<5%). No separate ceiling is needed and none is
imposed -- adding one back would recreate exactly the conflation this split removes.
(J2) drift_ok, a TWO-SIDED tripwire against a PINNED MEASURED root, below.

WHY TWO-SIDED. The old band was one-sided (maxeig <= band), so a root moving DOWN was invisible.
That is a real blind spot: this programme has produced two downward displacements that were
structurally meaningful (the iad content split at -1e-6, and the Stage F channel at -0.000142
once its RER content was severed). An unexplained fall in the jumper root is the same kind of
evidence as an unexplained rise, and is now caught.

THE TOLERANCE IS DELIBERATELY TIGHTER THAN ANY REAL CHANGE. Run-to-run reproduction at a fixed
model is exact to 9 decimals (measured repeatedly 2026-08-04), so EIG_DRIFT_TOL = 1e-5 relative
is ~1e4 x the numerical noise and BELOW every structural displacement measured to date
(+0.0057% consumption split, +0.0532% export split, +0.0625% import substitution). That is the
intent: any adjudicated change FIRES this gate and must be RE-PINNED DELIBERATELY, with the new
measurement recorded in the history below. It is the check_weight_closure.py (h)/(j) hash idiom
and the sd_gap_decomp.m M1 control idiom, applied to the jumper root.

HOW TO RE-PIN (the whole procedure):
1. Run the gate; it FAILS and prints the measured max|eig| and the pinned value.
2. Satisfy yourself the displacement is INTENDED and that bk_ok still passes (determinacy is
the thing that actually matters; drift_ok is a notification, not a veto).
3. Paste the measured value into EIG_PIN below WITH a one-line note saying what moved it.
Never widen EIG_DRIFT_TOL to make a change fit -- that is the failure mode this replaced.

PIN HISTORY (each value measured at the model stated, never inferred):
REGIME=2 HYBRID   1.088646  -- 2026-08-04, post Stage A + consumption VA split + iad import
split + Stage E. Export split and Stage F both DISABLED.
REGIME=2 HYBRID   1.089898  -- 2026-08-04, EXPORT CONTENT SPLIT (au_pac.mod m_xres/n_xres) and
STAGE F IMPORT SUBSTITUTION (phi_msub=1) both LANDED, on the
discharged §1.-4 adjudication. Displacement +0.001251 = +0.1150%
of level. MEASURED per-edge and jointly on one compile
(research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/
combined_displacement_probe.txt): export split alone +0.000579
(+0.0532%), import substitution alone +0.000681 (+0.0625%), sum
of parts +0.001260, measured combined +0.001251 -- a cross-term
of -8.3e-06, i.e. -0.66% of the sum, so the two are very
slightly SUB-additive. Re-measured rather than extrapolated
because the earlier ~3% cross-terms were taken at the
pre-Stage-E model. bk_ok holds throughout (n_exp==nsfwrd==3),
which is what determinacy actually requires; the ruling's
determinacy margin runs to 1.1183, so this consumes ~4% of it. [superseded 2026-08-07: verified point now 1.2075]
REGIME=2 HYBRID   1.089873  -- 2026-08-04, the EXPORT IDENTITY CALIBRATION: eta_xm 1.0 ->
1.2235, chi_iad_x 1 -> 0.744662 (mu_iad_x/mu_iad_e_x trimmed by
the same factor), q_iad_xnr 1 -> 1.705474. Displacement
-2.34e-05 relative = -0.0023% of level, i.e. DOWNWARD and ~50x
smaller than the export split's. Adjudicated: bk_ok holds
(n_exp == nsfwrd == 3) and the move is toward, not away from,
the analytic 1/beta_uip root. Worth noting the tripwire earned
its keep here -- the OLD one-sided band (maxeig <= ceiling)
would have been silent on a downward move of any size.
REGIME=2 HYBRID   1.089948  -- 2026-08-04, STAGE H (rent consumption = dwellings VA, chi_csup=1)
+ STAGE I (three-way export content and the agriculture supply
channel, chi_xag=1). Displacement +6.88e-05 relative = +0.0069%
of level. Adjudicated: bk_ok holds (n_exp == nsfwrd == 3), and
the size is as the ROOT_DISPLACEMENT_RULING.md §3 rule predicts
-- Stage H reads yhat_dw_gap (no FX content, cheap) while Stage
I adds a new driver to dln_x, which IS exchange-rate coupled, so
the cost is an order of magnitude above Stage G's zero and an
order below the export split's +0.0532%.
REGIME=2 HYBRID   1.089919  -- 2026-08-04, STAGE J (mining capex routed as an ordinary
capital-goods dollar on both sides, chi_mcapex=1) + STAGE K
(dwelling investment given its own I-O content, m_ih/n_ih from
the io_bridge IOIG-3001 carve, chi_iad_ih=1.687709), together
with the s_m/s_n closure re-derivation both force. Displacement
-2.63e-05 relative = -0.0026% of level, i.e. DOWNWARD -- the
same order and the same sign as the export identity calibration
above, and for the same reason: neither stage adds a driver to
an FX-coupled equation. Stage J moves a VA-content coefficient
and an iad weight; Stage K moves two content literals and one
iad weight. Per ROOT_DISPLACEMENT_RULING.md §3 the expensive
edges are the ones that re-load dln_x (exchange-rate driven,
s_gap is the jumper's own state), and neither of these does.
Adjudicated: bk_ok holds (n_exp == nsfwrd == 3).
REGIME=1 full-MCE 2.216602  -- 2026-08-04, Stages J + K (see the HYBRID entry above).
Displacement -1.09e-05 relative = -0.0011% of level, DOWNWARD.
⚠ RECORDED AS A CHANGE OF CHARACTER, not just a new number: the
note below says this root "has been materially insensitive to
every demand-side change measured in this programme (every Stage
moved it by <= 1e-6)", and that is no longer true -- this move is
~20x larger. The reason is that Stages J/K move the CLOSURE
scalars s_m/s_n, so every m_*/n_* content moves at once, and
under REGIME=1 the PAC blocks are forward jumpers whose targets
read the demand accumulators. Earlier stages moved one leg at a
time. bk_ok holds (n_exp == nsfwrd == 11) and the analytic PAC
root 1/(beta_pac*(1-b0_n)) ~ 2.0548 is unmoved, so this is
adjudicated as intended; the sentence below is left standing as
the record of what was true when written.
REGIME=1 full-MCE 2.216626  -- earlier same day. The full-MCE root is the PAC jumper
1/(beta_pac*(1-b0_n)), analytically ~2.0548; it has been
materially insensitive to every demand-side change measured in
this programme (every Stage moved it by <= 1e-6).
REGIME=2 HYBRID   1.090201  -- 2026-08-05, STAGE R: the c_hat income-base renormalisation
(divide by s_inc_dom, the steady-state domestic-income share).
Displacement +3.80e-05 absolute = +0.0035% of level, i.e. 9.3%
of the 0.041% §1.-4 band. ADJUDICATED: bk_ok held throughout
(n_exp == nsfwrd == 3); c_hat feeds diff(ln_c_level), the largest
demand accumulator, so a displacement an order above Stage P's
-4.6e-06 is expected and is still 6x below PHASE 1's +2.44e-04.
REGIME=2 HYBRID   1.090163  -- 2026-08-04, PHASE 1: the I-O bridge basis rewrite (Table 5/
Table 3 numerator/denominator instead of Table 7-on-Table 2)
PLUS the leg-carve fix (m_ib repointed to BUSINESS GFCF and the
gi legs given their own m_gi/n_gi). Displacement +2.44e-04
absolute = +0.0224% of level -- an ORDER OF MAGNITUDE above any
single Stage, and expected: this is the first change that moves
EVERY demand-accumulator coefficient at once (s_m 0.985389 ->
1.004045, s_n 1.245148 -> 1.270867) AND rewrites a leg's
structure, and the accumulator is FX-coupled through both the
Stage F import-substitution term and the export split.
ADJUDICATED: bk_ok holds (n_exp == nsfwrd == 3), which is what
determinacy requires; the ROOT_DISPLACEMENT_RULING §4 margin
runs to 1.1183, so this consumes ~4.3% of it (was ~4.1%). [superseded 2026-08-07: verified point now 1.2075]
The substantive tests are check_weight_closure (a)/(b), which
PASS at 1e-13 on the re-derived scalars.
⚠ Note the two regimes moved in OPPOSITE directions: R1 drifted
-5.86e-06 (inside tolerance, no re-pin) while R2 went up. That
is consistent with the R1 root being the PAC jumper and the R2
root the UIP/term-structure jumper -- they are different objects
and there is no reason for them to co-move.
2026-08-07 v2 re-pin: R2 1.090201 -> 1.090222 (+1.95e-05 rel), moved by the iad x-leg LEVEL
re-derivation (chi_iad_x 0.7447 -> 0.5309, q_iad_xnr 1.7055 -> 1.5829,
q_iad_xag precision fix; register §1.-17). The two-basis/O-CAP adoption
earlier the same day measured +1.5e-06 and needed no re-pin; this one is
a genuine calibration change and fired the tripwire as designed. R1
unchanged (drift -5.75e-06, inside tol).
2026-08-07 Package A re-pin: R2 1.090222 -> 1.090239 (+1.57e-05 rel), moved by the iad
import-basis re-derivation of EVERY leg (register §1.-18: the
wp1044 French mu literals -> AU I-O import contents; x-leg v2
need basis -> imp basis; principal's ruling). Same class as the
v2 re-pin above -- a genuine calibration change, tripwire fired
as designed, determinacy holds (root at 43.5% of the verified
1.2075 boundary). R1 measured at the same vintage: 2.216588936,
drift -5.89e-06 inside tol -- no re-pin, consistent with the R1
root being the PAC jumper (import-block reweights reach it only
through the weak NFA channel; see the 2026-08-04 note).
2026-08-07 chi_xdd re-pin:      R2 1.090239 -> 1.090256 (+1.54e-05 rel), moved by the PEER-B-residual
export crowd-out ADOPTION at chi_xdd=1 + the mu_iad_ig own-content
flip (register §1.-19; principal's ruling: internal consistency over
data fit). Same class as the two re-pins above -- a genuine wiring/
calibration change (demand legs now displace resource shipments),
tripwire fired as designed, determinacy holds (root at 43.5% of the
verified 1.2075 boundary; boundary re-measured this pass). R1
re-measured at this vintage -- see the report; re-pinned only if
outside tol per the standing R1/R2 independence note above.
2026-08-07 W1 re-pin:           R2 1.090256 -> 1.090356 (+9.16e-05 rel), moved by the xoth-content
displacement ADOPTION (chi_xddx=1, the endgame W1 — register §1.-20:
mining content of non-resource exports drawn from the fixed mining
pool, displacing x_res through the chi_xdd machinery; gate estimate
−0.0901 ON the I-O bound). Largest of the four same-day re-pins but
the same class: a genuine wiring change to the export block, tripwire
fired as designed, determinacy holds (root at 40.1% of the re-measured
1.2253 boundary). R1 re-measured this vintage — see the report.
2026-08-08 theta=0 closure re-pin: R2 1.090356 -> 1.091724 (+1.25e-03 rel), R1 2.216602 -> 2.216565
(-1.4e-05 rel), moved by the theta_dem/theta_dem_nmk = 0 CANDIDATE +
its closure devices (kappa_xq 0.24 via ln_wdr_cap, theta_rer_com 0.214,
chi_i10y_pv 4.00 on the i_10y/i_10y_eh split, chi_m_cyc 0.50;
chi_i10y_u ruled out by the ray attribution) -- the rate-block split is
a genuine wiring change; tripwire fired as designed, determinacy holds
at both regimes (research/model_build/ll_production/theta_zero_closure_2026-08-08/DIAG_PV.txt).
2026-08-08 P1 income-package re-pin: R2 1.091724 -> 1.092277 (+5.07e-04 rel), moved by the
household income re-plumbing (cross-model shortlist #1,
research/comparators/cross_model_comparison_2026-08-08/P1_SPEC.md): alpha_c_wb
wage-bill leg + alpha_tr_tauG transfer-rule bite with the
w_G_res/tau_G_res exact resource netting + recomposition-form c_hat
tilts (a_c_y KEPT 1.0 -- trend-absorption; the 0.7613 residual
variant was rejected by check_bk_var nonmon reversion). bk_ok holds
(n_exp==nsfwrd==3); R1 pin unmoved within tol.
2026-08-08 P2 fiscal-arithmetic re-pin: R2 1.092277 -> 1.091788 (-4.47e-04 rel), moved by the P2
package (research/comparators/cross_model_comparison_2026-08-08/P2_SPEC.md +
RUN_STATE.md P2 entry): w_G debt identity w/ nominal-growth erosion,
FR-BDF eq.125 FLOW-form tau_G rule (rho_stab_2=0.1, kappa_debt_fiscal
removed), kappa_wG_stab=0.25 target-form stock leg, revenue legs, AU
SS vector, tr_H_fisc Ricardian netting, alpha_tr_tauG=0.05 placeholder.
bk_ok holds (n_exp==nsfwrd==3); R1 pin unmoved within tol (+8.5e-07).
2026-08-09 P5/P6 re-pin: R2 1.091788 -> 1.091634 (-1.41e-04 rel), moved by the P5 adopted writeback
(alpha_c_wb 0.10 -> 0.18, estimated t_NW=2.27 — research/cross_model_
comparison_2026-08-08/P5_ADJUDICATION.md) and the P6 Tier-3 batch
(structural alpha_CIT = uc_k_ss/(1-tau_CIT_ss), cg_k capital-gains
smoother in uc_k, disciplined pcm_f drift — P6_LEDGER.md).
bk_ok holds (n_exp==nsfwrd==3); R1 pin unmoved within tol.
2026-08-09 XM consumption-alignment re-pin: R2 1.091634447 -> 1.090930852 (-6.45e-04 rel), moved by
the cross-model consumption package (research/cross_model_comparison_
2026-08-08/XM_CONSUMPTION_SPEC.md): C1 wealth joined the c_hat
recomposition (a_c_w now on wealth_gap - yh_inc_agg, completing the
ECB-MC OCOR adding-up eta_D = 1 - Sum beta_j), C2 transfers added to
the growth-form rule-of-thumb leg (FR-BDF-update eq.35 W_H + TG_H),
C3 a_c_pv = 1 makes the target's income-ratio layer read PERMANENT
income (pv_yh, live for the first time). The root moved DOWN -- away
from the boundary -- because C1 removes the free 0.119 wealth loading
on balanced income moves and C3 replaces a unit contemporaneous
loading with a discounted PV. bk_ok holds (n_exp==nsfwrd==3; root at
44.5% of the verified 1.2311 boundary); R1 measured 2.216575230,
drift +4.62e-06 inside tol -- no re-pin.
2026-08-09 XM-C4 adding-up re-pin: R2 1.090930852 -> 1.090770220 (-1.47e-04 rel), moved by the OCOR
propensities being raised to the family's own ordering with
eta_L+eta_T+eta_P+eta_D = 1 exactly (beta_cl 0.0716 -> 0.5135,
beta_ct 0.0477 -> 0.2735, beta_cp 0 -> 0.0937, a_c_w held at AU's
0.1193; ECB-MC Table 1 DE / ECB-BASE Table D.1 relative weights).
Root moved DOWN again -- in the recomposition form a bigger tilt
coefficient prices RECOMPOSITIONS, not the level, so it damps rather
than amplifies. bk_ok holds (n_exp==nsfwrd==3); full-MCE CPI headroom
IMPROVED (-0.1491 -> -0.1422 %/q against the 0.15 bound). R1 measured
2.216575160, drift +4.58e-06 inside tol -- no re-pin.
2026-08-09 XM follow-up re-pin: R2 1.090770220 -> 1.090895348 (+1.15e-04 rel), R1 2.216565 ->
2.216539019 (-1.17e-05 rel — first R1 re-pin since the theta closure;
it moved because XM-C5 changes the PAC block's own feedback, which is
where the R1 jumper lives). Moved by the consumption follow-up program
(research/blocks/households/consumption_followup_2026-08-09/): XM-C5 retiring the level-gap
hand-to-mouth legs (b_HtM/b_HtM_tr/b_HtM_pr -> 0), XM-P4 the ECB-MC
stock-flow wealth accumulation (theta_fw/s_fw/kappa_ihq), and
alpha_tr_tauG restored 0.05 -> 0.40. bk_ok holds in BOTH forward regimes
(n_exp==nsfwrd==3 and ==11); root at 44.5% of the verified 1.2311 boundary.
2026-08-09 XM housing re-pin: R2 1.090895348 -> 1.090871168 (-2.22e-05 rel), R1 2.216539019 ->
2.221156931 (+2.08e-03 rel — the LARGEST R1 displacement recorded,
and expected: XM-H1/H3 change the housing PAC block's own target
composition, and the R1 jumper set is 5 PV roots + 6 PAC roots).
Moved by the dwelling-investment package (research/
dwelling_investment_comparison_2026-08-09/COMPARISON.md): H1 routes
the rate channel through uc_h_gap (mortgage rate + adaptive capital
gain + property tax) retiring the bare policy-rate pair; H2 adds the
hd_gap scarcity leg so supply finally sees the shortage; H3 moves the
relative-price leg into the TARGET with FR-BDF's 4:1 new/existing
split and puts the accelerator in CHANGE form. bk_ok holds in both
forward regimes (n_exp==nsfwrd==3 and ==11); R2 at 44.5% of the
verified 1.2311 boundary. Note the level-price target did NOT trip
the near-unit-root hazard that keeps beta_rent_ph at zero.
2026-08-09 XM business-investment re-pin: R2 1.090871168 -> 1.090849322 (-2.00e-05 rel); R1
2.221156931 -> 2.221157629 (+3.14e-07 rel, INSIDE tol, re-pinned
anyway so the pair is measured at one model). Moved by the
business-investment package (research/
business_investment_comparison_2026-08-09/COMPARISON.md): XM-B1
puts the USER COST inside the lambda_kacc Tobin-q gap at the
derived theta_kq = sigma_nm/(1-alpha_nm), and its twin XM-B2
derives a_rKB_uc = 100*(1-rho_rKB_aux)/uc_k_ss = 33.875 (was a
free 60). Both touch the ib_nm PAC block's own feedback, which is
where the R2 jumper lives; the small size is expected because the
pair is deliberately LONG-RUN and IMPACT neutral (LR d log K/d log
UC -0.812 -> -0.8255, the structural value). XM-B4 adds the
(1-delta_k) capital-gains weight; XM-B3a re-points cg_k to the new
rp_k index. XM-B3b (the relative-price LEVEL leg) is SWITCH-GATED
OFF (chi_rpk=0) and contributes nothing to this pin. bk_ok holds
in both forward regimes (n_exp==nsfwrd==3 and ==11); R2 at 39.3%
of the verified 1.2311 boundary.
2026-08-09 XM-B3b ADOPTION re-pin: R2 1.090849322 -> 1.090767552 (-7.50e-05 rel, the largest R2
displacement of the business-investment programme); R1
2.221157629 -> 2.221158884 (+5.65e-07 rel, inside tol, re-pinned
so the pair is measured at one model). Moved by flipping
chi_rpk 0 -> 1 (principal's ruling): the relative price of
business capital goods now enters uc_k as a LEVEL at the derived
loading uc_k_ss/100, which is the FR-BDF eq.65 / ECB-MC
DE_Y_ITD form and opens the AU exchange-rate -> imported-
capital-goods -> investment channel (1-omega_pib = 32.2% of AU
business capital goods are imported). The R2 jumper lives in the
ib_nm PAC block, and this adds a whole new persistent driver to
its target, so a displacement an order larger than XM-B1/B2's is
expected. bk_ok holds in both forward regimes (n_exp==nsfwrd==3
and ==11); R2 at 39.3% of the verified 1.2311 boundary. See also
the NM_REV_EXEMPT adjudication in check_bk_var.m, which this
adoption required.
2026-08-09 XM-P DEMAND-DEFLATOR re-pin: R2 1.090767552 -> 1.090745458 (-2.03e-05 rel); R1
2.221158884 -> 2.221305094 (+6.58e-05 rel). Moved by the four
demand-deflator short-run cost loadings (au_pac.mod parameter
block, "Other deflator OLS"): alpha_pib -0.0861 -> 0,
alpha_pih -0.0554 -> 0.6100, beta_pih_m -0.0194 -> 0.0237,
alpha_px -0.0333 -> 0.3062, b_ECM_pih 0.0080 -> 0.07. All five
replaced INSIGNIFICANT estimates (|t| = 0.24 to 1.71); three were
wrong-signed. The displacement is expected and its DIRECTION is
the point: R2 moved AWAY from the boundary, and both forward
regimes' nominal margins IMPROVED (R2 pi_au peak -0.0433 ->
-0.0432; R1 -0.1375 -> -0.1361, i.e. MCE headroom against the
0.15 wall 8.3% -> 9.3%). bk_ok holds in both (n_exp==nsfwrd==3
and ==11); R2 still at 39.3% of the verified 1.2311 boundary.
REGIME=0 passed outright.
2026-08-09 XM-Q re-pin: R2 1.090745458 -> 1.090782617 (+3.41e-05 rel); R1 2.221305094 ->
2.221430536 (+5.65e-05 rel). Moved by the principal-authorised
§1.-28 deferrals: the energy/food CPI LEVEL ECMs (ECB-MC eq.40/41,
43/44 -- four new endogenous levels and two new EC gaps) and the
pi_c own lag rho_pc = 0.6609 (t=+17.02). A new state entering the
CPI aggregate and a new AR root in the model's central consumer
price both bear directly on the nominal block, so a displacement of
this order is expected. bk_ok holds in both forward regimes
(n_exp==nsfwrd==3 and ==11); R2 still at 39.3% of the verified
1.2311 boundary. ⚠ THE FULL-MCE NOMINAL MARGIN IMPROVED SHARPLY:
R1 pi_au peak -0.1361 -> -0.1078 %/q, i.e. headroom against the
0.15 wall 9.3% -> 28.1%. The wall §1.-23 reopened is now the least
binding it has been in this programme, and CPI persistence is why.
2026-08-09 XM-R re-pin: R2 1.090782617 -> 1.090795502 (+1.18e-05); R1 2.221430536 ->
2.221362724 (-3.05e-05). Moved by re-fitting the demand-deflator
short-run coefficients on a REPAIRED data layer:
data/l2_data_layer.mat carried a TIME-SCRAMBLED piQ (corr 0.0203
with the ABS GDP IPD at every lead/lag from -6 to +6, right
distribution, no time ordering; 1.0000 after regeneration), and
every deflator estimator reads it. alpha_pih 0.6100 -> 0.2560 and
alpha_px 0.3062 -> 0.5930 now carry SIGNIFICANT estimates rather
than XM-P's imposed values; the persistences moved only in the
third decimal. bk_ok holds in both (3 and 11); R2 unchanged at
39.3% of the boundary; MCE nominal margin essentially unmoved
(-0.1078 -> -0.1081).
2026-08-10 XM-F financial-block re-pin: R2 1.090795502 -> 1.090934522 (+1.27e-04 rel, the
largest R2 displacement since the P1 income package); R1
2.221362724 -> 2.221333849 (-1.30e-05 rel). bk_ok holds in
BOTH (n_exp==nsfwrd = 3 and 11) — determinacy is untouched;
only the jumper root moved. Two adjudicated changes:
(1) beta1_tp 1.0 -> 0 (the term premium's domestic cyclical
loading, never estimated, wrong-signed against every AU point
estimate, and double-counting chi_i10y_pv), and (2) the
mortgage-rate VINTAGE correction omega_lh 0.8829 -> 1.0 /
rho_lh 0.7996 -> 0.7917 / spread_lh 0.6851 -> 0.6183, off the
posted-Standard rate onto the discounted vintage. Both touch
the long rate, so an R2 move of this size is expected: (1)
removes a cycle->i_10y_eh leg outright and (2) severs i_10y
from i_lh (omega_lh=1 leaves the mortgage rate pure-cash), so
the long rate loses one of its four domestic readers.
Behaviour: VAR monetary trough -0.5123 -> -0.5192 (1.3%
deeper), HYBRID -0.5248 -> -0.5267, MCE -0.4925 -> -0.5031;
the visible move is VAR s_gap peak +0.9444 -> +0.7448 (-21%,
the alpha_s_rlong leg reads i_10y_eh and beta1_tp was feeding
it) with pi_au essentially unmoved (-0.0545 -> -0.0548)
because the FX change is in the Q19 tail, not the Q5 peak.
⚠ MCE nominal margin WORSENS: -0.1081 -> -0.1127 against the
0.15 wall, headroom 27.9% -> 24.9%. Disclosed, not blocking.
2026-08-10 (VAR-EXPECTATIONS re-read, register §1.-33): R2 1.090934522 -> 1.090951449
(drift +1.55e-05, i.e. +0.0014% of level; bk_ok=1 throughout,
determinacy never in question -- the jumper root moved because
the belief companion did). CAUSE: the two adopted belief
persistences, rho_u_gap 0.9123 -> 0.8261 and rho_g_belief
0.8823 -> 0.7399, both of which were PRIOR-DOMINATED
calibrations (4-9% data contraction) overriding significant
estimates; h_pac x6 and all five pv_* literals regenerated.
R1 (full-MCE) drift -1.74e-10 => UNCHANGED, correctly: the
b_* block is not built under REGIME=1.
★ THE HEADLINE IS A SIGN FIX, NOT A MAGNITUDE: the VAR-regime
monetary FX response was a DEPRECIATION (s_gap peak +0.745%
@Q20) while both forward regimes appreciated (-0.336 @Q4,
-0.642 @Q4). It is now -0.523% @Q7, i.e. the three regimes
finally agree in sign. Mechanism: pv_i_uip loads b_u_gap at
-15.65 (the largest term in the vector), so an over-persistent
belief unemployment gap turned the expected policy path
NEGATIVE within ~6q of a tightening; cumulative 16q pv_i_uip
response to 100bp goes +0.027 -> +0.644. Magnitudes: VAR yhat
-0.5192 -> -0.5380, HYBRID -0.5267 -> -0.5281, MCE unmoved.
2026-08-10b (Tier-3 Leg D kappa_w re-pin, same register entry): R1 2.221333849 -> 2.221311893.
Re-pinned although the gate PASSED: the measured drift was
-9.88e-06 against a 1e-5 tolerance, i.e. 99% of budget consumed,
so the NEXT change of any size would have tripped R1 and been
mis-attributed. Cause is kappa_w 351.7 -> 416.9313 (the wage
Phillips slope enters the forward solution). R2 unmoved
(+3.19e-10) -- kappa_w does not touch the HYBRID jumper root.
⚠ MCE nominal margin THINS: pi_au -0.1127 -> -0.1296 %/q against
the 0.15 wall, headroom 24.9% -> 13.6%. Disclosed, not blocking;
this is the narrowest the MCE nominal margin has been.
2026-08-11 kappa_w RE-PIN + belief-package settle: R2 1.090951449 -> 1.090946524 (-4.51e-06 rel,
45% of budget, PASSING); R1 2.221311893 -> 2.221311789 (-4.70e-08).
TWO DISTINCT CAUSES, separated because they attribute differently.
R2 is the RULING-1/3 BELIEF PACKAGE (beta_pc_m_belief 0.0193 et al.
+ the h_pac/pv regen): the five pv_* literals ARE the forward jumpers
under REGIME=2, so re-minting them re-prices that root directly. It
had sat unadjudicated since the package landed. R1 is kappa_w
416.9313 -> 417.2426 (Tier-3 Leg D), the parameter the 2026-08-10
re-pin already identified as R1-touching and R2-neutral -- and the
split here CONFIRMS that attribution independently: kappa_w moved R1
and left R2 bit-identical (1.090946524 before and after the re-pin),
while the package moved R2 and left R1 alone. Both re-pinned so the
pair is measured at ONE model. Tolerance NOT widened. Determinacy
never in question (bk_ok=1 throughout, n_exp==nsfwrd in both).
⚠ HISTORY GAP (noted 2026-08-14): between this entry and the next, EIG_PIN.R2 moved
1.090946524 -> 1.089515857 and R1 2.221311789 (unchanged) without entries here — the
2026-08-13 Beveridge-block and g_hat removals (register §1.-38/§1.-41, dimension changes
438->431->430) re-pinned in check_bk.m without appending this history. Recorded so the
chain of custody is honest; the per-change measurements live in those sessions' gate runs.
2026-08-14 forward-PV cycle-anchor re-pin: R2 1.089515857 -> 1.089361258 (-1.42e-04 rel);
R1 2.221311789 unchanged (measured 2.221310748, drift -4.69e-07,
inside tol). Moved by the four forward-PV cycle anchors
(pv_anchor_i/uip/rlh/ugap, rho_pv_anchor=0.995, PVMODE_*==1
branches only — research/model_build/ll_production/shock_longrun_2026-08-14/): each forward
PV now prices its argument NET of a slow anchor so its fixed point
matches the belief-VAR literal (zero / ibar-consistent). This is
the fix for the REGIME=1/2 permanent-shock long-run failures
(R1 GDP +1.55% on a +1% eps_pop_bar, regime-divergent eps_tot_perm
destination). The R2 jumper is the UIP/term-structure root and the
anchors enter exactly that block, so a move of this size is
expected; the R1 PAC jumper is untouched, consistent with the
anchors reading only rate/labour gaps. bk_ok holds in both
(n_exp==nsfwrd==3 and ==11); REGIME=0 build BIT-IDENTICAL
(430/92/734; A4 evidence in the research folder).

## FX_PHASE_TOL

*parameter. Lifted 2026-08-12 from `dynare/gates/check_bk.m` pre-lift L551; `dynare/gates/check_bk_var.m` pre-lift L355; `dynare/gates/check_bk_var.m` pre-lift L413.*

RE-PINNED 2026-08-11 (R1 LANDED, principal sign-off): R2 0.612466 -> 0.796661, R1 0.137399 ->
0.214134. CAUSE, and it is the same in both: the alpha_s_rlong leg now reads i_10y_eh NET OF
cp_gap, so the sovereign premium no longer damps the monetary depreciation hump. Under a
tightening, output falls -> the fiscal position worsens -> cp_gap rises -> the OLD leg produced
extra APPRECIATION, holding the hump down. That damping was WRONG-SIGNED (in UIP a fall in the
country premium APPRECIATES), so removing it is correct economics and the larger hump is an
UNMASKING, not a degradation -- the same pattern as the FEER leg before FIX-A, and uc_h_gap /
b_s_gap before that. The APPRECIATION phase is essentially untouched in both regimes (R2 trough
-0.3207%, R1 -0.6822%), i.e. the monetary-transmission claim fx_ok guards is unaffected.
⚠ FX_PHASE_TOL was NOT widened. ⚠ Both remain below 1.0, past which the medium-run FX response
would reverse sign; R2 now sits 0.20 from that boundary. research/blocks/trade_fx/sgap_wedge_2026-08-11/.
AFTER the kappa_w 417.2426 re-pin (was
R2 0.612364 / R1 0.137220 at kappa_w
416.9313). Moves of +1.0e-04 and +1.8e-04
-- kappa_w feeds the wage block, which
reaches s_gap through the price legs.
RE-PINNED 2026-08-14 (forward-PV cycle anchors, research/model_build/ll_production/shock_longrun_2026-08-14/): R2
0.796661 -> 0.769819, R1 0.214134 -> 0.227971. Both PASSED the one-sided check before the
re-pin (R2 moved DOWN, R1 +0.0139 within the +0.02 tol); re-pinned anyway so the next
change is measured against this model, not cumulatively. Cause: pv_anchor_uip/pv_anchor_i
slightly damp the Q15-19 depreciation hump's expected-path component in both forward
regimes while leaving the Q2-4 appreciation trough near-intact (R2 trough -0.3024%,
R1 -0.5896%; fx_ok=1 in both). Tolerance NOT widened.
Re-pinned so all pins sit at ONE model.

★★★ RE-PINNED UP 2026-08-11 WHEN R1 LANDED (principal sign-off): 0.449341 -> 0.929477. This
REVERSES most of the move FIX-A bought earlier the same day, and that is understood and accepted,
not overlooked. The hump grew +0.2825% -> +0.5743% @Q20 while the APPRECIATION phase -- the actual
monetary-transmission claim, which fx_ok guards -- is essentially untouched (-0.6286% -> -0.6178%
@Q7). CAUSE: the alpha_s_rlong leg now reads i_10y_eh NET OF cp_gap, so the sovereign premium no
longer damps the hump. Under a tightening, output falls -> fiscal position worsens -> cp_gap rises
-> the OLD leg produced extra APPRECIATION. That damping was WRONG-SIGNED: in UIP with a country
premium, a FALL in the premium lowers the domestic rate AND APPRECIATES the currency, so the model
had a commodity boom improving the fiscal position and WEAKENING the AUD. Removing it is correct
economics and every reference model agrees (FR-BDF and ECB-(RE)BASE read policy-rate expectations
only; ECB-BASE keeps the TERM premium, which R1 also keeps, and has no sovereign premium in its FX
equation at all). The bigger hump is therefore an UNMASKING, not a degradation.
⚠ WHAT WAS BOUGHT WITH IT: the permanent-ToT s_gap wedge is CLOSED STRUCTURALLY (+0.0868% ->
-0.0000%, every leg terminating at zero individually), which RETIRED the NM_REV_EXEMPT_S exemption
entirely -- see that block above. An exemption was removed, not added.
⚠ FX_PHASE_TOL NOT WIDENED. ⚠ 0.9295 is 7% below 1.0, past which the medium-run FX response would
reverse sign. That margin is thin and is the reason this is the THIRD re-pin of this quantity in
three weeks; treat any further growth as blocking. Alternatives were measured and all failed:
quasi-differencing the drivers (V1, transmission collapses 3.5x), dropping either rate leg
(V2a/V2b), recalibrating (a_rl, a_uip) jointly, and structural strip-back -- every configuration
keeping a live commodity channel lands above the forward range, because the R0-vs-forward gap IS
the rho_s accumulation and shared coefficients cannot close a branch-asymmetric gap.
research/blocks/trade_fx/sgap_wedge_2026-08-11/ (FINDINGS.md, FX_REFERENCE_COMPARISON.md, 21 artefacts).
% (historical) RE-PINNED DOWN 2026-08-11 when M7 FIX-A
landed: 0.999298 -> 0.449341. This is a RATCHET TIGHTENING, the
first this pin has had -- every prior move was upward. The hump
fell +0.5605% -> +0.2825% @Q19 while the appreciation DEEPENED
-0.5609% -> -0.6286% @Q7, so the improvement is in the tail only
and monetary transmission got better, not worse. REGIME=0 now sits
INSIDE the forward-regime range (full-MCE 0.1423 < 0.4493 <
HYBRID 0.6232) instead of above both. The headroom warning that
stood here for one morning is DISCHARGED. Provenance and the
rejected general correction: research/blocks/trade_fx/bop_netlending_2026-08-11/
M7_DEEP_DIVE.md and the FIX-A note at [name='s_gap'].
PRIOR HISTORY (the 2026-08-11 BOP-1 entry, kept because it records
why the pin was briefly at ~1.000): the chi_nfa_i net-interest leg
moved it 0.969508 -> 0.999298; that move was real, correct
economics, and is now more than reversed by FIX-A.
⚠⚠ ADJUDICATED, NOT ABSORBED, AND THE HEADROOM IS NOW GONE. The
hump grew +0.5446% -> +0.5605% @Q20 (+2.9%) while the APPRECIATION
phase -- the actual monetary-transmission claim -- is untouched
(trough -0.5617% -> -0.5609% @Q7). Cause is understood and is the
correct economics: a tightening appreciates the AUD, worsens the
trade balance, accumulates foreign debt, and that debt now ACCRUES
INTEREST, so the later FEER correction is bigger. chi_nfa_i=0.50 is
estimated (HAC t 7.43, ex-COVID 0.483) and is not negotiable against
a stylised fact. HYBRID and full-MCE both still PASS fxphase.
⚠⚠ BUT THE RATIO IS NOW 0.9993 ~ 1.000: at 1.0 the medium-horizon
DEPRECIATION exactly equals the impact APPRECIATION, and past it the
overshoot reverses the sign of the medium-run FX response. Only
FX_PHASE_TOL now stands between the model and that boundary. This is
the M7 quantity, and BOP-1 measured WHY it is so sensitive: the gain
is 1/theta_nfa = 20, and theta_nfa has NO empirical support at all
(AU NIIP/GDP AR(1) rho = 1.0078, ADF-style t = +0.52 -- a unit root
is not rejected). Treat any further growth in this hump as BLOCKING
and resolve M7 rather than re-pinning a third time.
research/blocks/trade_fx/bop_netlending_2026-08-11/.

move (~0.03 across 5.1182->8.5191): a change that shifts the
phase balance enough to matter must be ADJUDICATED and RE-PINNED,
never absorbed. Do not widen it. History:
567617b9 (wrong-signed pin, pre-fix)  1.420
efae26ff+bb00f5ed (sign fix)          0.969392
4d184af1 + kappa_w 417.2426           0.969508  <- pinned

## FX_WIN

*parameter. Lifted 2026-08-12 from `dynare/gates/check_bk.m` pre-lift L530; `dynare/gates/check_bk_var.m` pre-lift L311.*

--- FX SIGN ASSERTION on the monetary shock (2026-08-10, register §1.-33) -------------------
A 100bp tightening must APPRECIATE the AUD (s_gap < 0; the UIP equation enforces the sign via
-alpha_s_uip*pv_i_uip with alpha_s_uip > 0). The forward regimes have always had this right --
it was the PRODUCTION VAR regime that shipped a wrong-signed response (+0.745% @Q20) for several
re-pin cycles because nothing tested the sign. The assertion is mirrored here so the property is
guarded in all three regimes rather than only the one that broke; see check_bk_var.m for the
full diagnosis. Kept OUT of irf_ok so the report can distinguish "insane magnitude" from
"wrong sign" -- they have completely different causes.

⚠ RE-SPECIFIED 2026-08-11, mirroring check_bk_var.m -- read the long note there for the
derivation. In summary: the response is TWO-PHASE in all three regimes (appreciation trough
Q3/Q4/Q7, depreciation hump Q15-Q20), so max|s_gap| reports which phase is BIGGER, not the sign.
The replacement is two legs, and the second carries the power -- verified against the historical
wrong-signed configuration at 567617b9, which had a perfectly well-formed appreciation phase
(first-12q mean -0.2954) and was distinguished only by its hump/trough ratio (1.420 vs 0.969).
An appreciation-phase test alone would therefore have been a WEAKENING.
Pins are per regime and were measured at one model on 2026-08-11 (diagnostics/fx_sign_phases.m).
The forward regimes are not close to their flip point (0.137 and 0.612); REGIME=0 is, and its
hump is majority-owned by the FEER leg whose rho_s level gain is register M7's open item.

--- FX SIGN ASSERTION on the monetary shock (2026-08-10, register §1.-33) -------------------
A 100bp tightening must APPRECIATE the AUD. Convention: s_gap < 0 = appreciation (it is the
sign the UIP equation enforces -- s_gap = ... - alpha_s_uip*pv_i_uip + ... with alpha_s_uip > 0,
so a higher expected domestic rate path lowers s_gap).

WHY THIS EXISTS. The pin file already carried a [SIGN OK] assertion for the COMMODITY shock and
none for the monetary one, and that gap let a wrong-signed production-regime response ship: the
VAR-regime pin read s_gap peak +0.745% @Q20 (a DEPRECIATION) across several re-pin cycles while
both forward regimes appreciated. Cause was an over-persistent belief unemployment gap driving
pv_i_uip negative (it loads b_u_gap at ~-10, its largest term), so the expected policy path
turned negative within ~6q of a tightening. Every other leg of this gate passed throughout --
magnitude was sane, the IRF reverted, the nominal block was in band. Only the SIGN was wrong,
and nothing tested it.

⚠ RE-SPECIFIED 2026-08-11. The peak test above was measuring something other than what it says.
The response is TWO-PHASE in ALL THREE regimes -- an appreciation trough (VAR Q7, HYBRID Q3,
MCE Q4) followed by a depreciation hump (Q15-Q20) -- so max|s_gap| over 200q reports WHICH PHASE
IS BIGGER, not the sign of the monetary FX response. Measured hump/trough ratios at the
2026-08-11 configuration: MCE 0.137, HYBRID 0.612, VAR 0.969. The production regime sits 3% from
the flip, which is why kappa_pi_belief appeared to have a hard ceiling between 7.0 and 8.0 --
nothing structural breaks there, the two nearly-equal phases just swap ranking.
(diagnostics/fx_sign_phases.m, fx_sign_decomp.m, fx_sign_sensitivity.m.)

WHERE THE HUMP COMES FROM. Decomposed at the shipped configuration, the Q20 hump (+0.5443) is
+0.3035 the -alpha_s_nfa*(nfa_gdp-nfa_bar) FEER leg, +0.1288 the PPP leg, +0.0744 the real-long
leg and only +0.0375 the pv_i_uip belief leg. It is a NET-FOREIGN-ASSET STOCK ADJUSTMENT --
tightening appreciates, the trade balance worsens, NIIP falls, the FEER leg pushes back -- which
is a legitimate live channel, not a belief-block artefact. It is REGIME=0-sized because rho_s
turns that leg's flow coefficient into a 1/(1-rho_s)=4.44x level gain here (0.889 pp RER per pp
NIIP) that the forward branch does not have (0.200): register M7 / §5.21 / §5.36, still open.
Measured in memory (diagnostics/fx_sign_sensitivity.m, nothing landed): at the forward branch's
gain the VAR ratio falls 0.969 -> 0.443 and the appreciation DEEPENS to -0.6286.

⚠⚠ THE REPLACEMENT IS TWO LEGS, AND THE SECOND ONE CARRIES THE POWER. Verified against the
historical defect at 567617b9 (the wrong-signed +0.745% @Q20 pin): that configuration had a
PERFECTLY WELL-FORMED appreciation phase -- first-12q min -0.5245, mean -0.2954 -- so an
appreciation-phase test ALONE would NOT have caught it and would have been a WEAKENING. What
distinguished it was the ratio: 1.420 then versus 0.969 now. The old peak test was accidentally
doing the ratio test's job. So: fx_ok states the economic claim and is now actually tested on the
horizon over which it is a claim about monetary transmission; fx_phase_ok is a PINNED RATCHET on
the phase balance, which is where the discriminating power lives. Both must hold.

## N

*parameter. Lifted 2026-08-12 from `dynare/pins/irf_uncertainty_bands.m` pre-lift L295.*

% --- Step 5: Monte Carlo draws ----------------------------------------------
Draw count: default raised 50 -> 200 (NEXT_STEPS 1.3, 2026-07-25) so the fan is
publication-grade for RDP Sec 11.2. Override with AUSPAC_C18_N for a quick probe.

## NM_END_PIN

*parameter. Lifted 2026-08-12 from `dynare/gates/check_bk_var.m` pre-lift L240.*

---- NM_END_PIN: the tail itself, in levels, pinned independently of the ratio (2026-08-09) ----
Added because the XM-Q re-pin above showed the ratio moving purely through its denominator.
THIS is the economically meaningful quantity: the permanent hold a permanent ToT shock keeps
on the aggregate output gap, in per cent. It has been -0.025% / -0.029% / -0.029% across the
last three model vintages, i.e. it barely moves, which is exactly why pinning it is cheap and
informative. Never widen this to make a change fit; re-pin deliberately, same procedure.

## NM_REV_EXEMPT

*parameter. Lifted 2026-08-12 from `dynare/gates/check_bk_var.m` pre-lift L92.*

---- NM_REV_EXEMPT: the reversion leg is the WRONG TEST for the one PERMANENT shock ----
ADJUDICATED 2026-08-09 (XM-B3b adoption). eps_tot_perm is the ONLY unit-root shock in
nm_shocks; eps_g/eps_pcom/eps_q/eps_q_us/eps_wdr are all transitory and end at ~0.000.
"Does the GAP return to zero" is a stationarity requirement for a TRANSITORY shock. For a
PERMANENT real shock, in a model where potential is capital-inclusive (closed item,
family-universal) and the demand-vs-value-added reconciliation is deliberately un-forced
(theta_dem=0; register §1.-20, CLOSED), a permanent level wedge in the AGGREGATE gap is an
architectural property, not an instability. Four things make this a measurement, not an excuse:
(i)   stationarity is verified INDEPENDENTLY and exactly -- max|eig(T)| = 1.000000, no root
above unity, and diagnostics/xmB_totperm_probe.m traces yhat_au FLAT from Q400 to
Q6000. It SETTLES. The reversion leg is a divergence detector; there is no divergence.
(ii)  this file already says so, above: "MAGNITUDE is the binding signal (gaps revert at
max|eig(T)|=1.0); reversion kept as a secondary stationarity guard."
(iii) frev = 0.10 was calibrated against the MONETARY IRF, where "|end|/|peak| ~ 0.003,
30x headroom". It was never calibrated for a permanent shock, and on the INCUMBENT
model eps_tot_perm already sat at 9.1% -- one tenth of a point from firing. The
threshold was mis-specified for THIS shock before XM-B3b existed.
(iv)  this is NOT a switch-off. The MAGNITUDE leg stays binding, and the exempted ratio is
PINNED and re-checked every run, so it cannot quietly grow. That is the EIG_PIN idiom
(check_bk.m) applied to the permanent-shock tail: a mis-specified threshold replaced
by a ratchet, not removed.
HOW TO RE-PIN: same procedure as EIG_PIN. Run; satisfy yourself the displacement is INTENDED
and that max|eig(T)| still holds at 1.0; paste the measured value with a one-line note.
Never widen NM_REV_PIN_TOL to make a change fit -- that is the failure mode this replaced.
PIN HISTORY (each value measured at the model stated, never inferred):
0.0912 -- 2026-08-09, pre-XM-B3b incumbent (end -0.025% / peak -0.277%).
0.1048 -- 2026-08-09, XM-B3b ADOPTED (chi_rpk=1): the relative-price LEVEL leg in uc_k gives
a permanent ToT shock a permanent hold on the capital stock, hence on potential,
which demand-side GDP does not fully follow (imported machines raise capacity
without raising GDP). Principal's ruling, business-investment family re-read.
0.1656 -- 2026-08-09, XM-Q ADOPTED (energy/food CPI level ECMs + pi_c own lag).
⚠⚠ THE RATIO FIRED ON AN IMPROVEMENT, AND THAT IS A FLAW IN THE METRIC, NOT IN
THE MODEL. The NUMERATOR -- the permanent hold on output, which is the thing this
ratchet exists to watch -- IS UNCHANGED at end = -0.029%. What moved is the
DENOMINATOR: the transitory peak shrank -0.273% -> -0.173% (-37%) because XM-Q
replaced the reduced-form commodity->CPI legs with the structural fuel-import
channel, so a permanent ToT shock now produces more inflation, the Taylor rule
leans harder, and the output dip is smaller. A ratio pin reads a smaller dip as a
worse tail. max|eig(T)| = 1.000000 throughout; nothing about stationarity changed.
THE LESSON, AND THE FIX: a ratchet on a RATIO can be tripped from either end. An
ABSOLUTE pin on the tail itself (NM_END_PIN, added below) is added alongside, so
the quantity that actually matters is ratcheted directly and the ratio can be
re-pinned on its merits without ever un-watching the tail.

## NM_REV_EXEMPT_S

*parameter. Lifted 2026-08-12 from `dynare/gates/check_bk_var.m` pre-lift L136.*

---- SECOND EXEMPT PAIR, ADDED 2026-08-11 WITH M7 FIX-A: (eps_tot_perm, s_gap) ----
⚠⚠ READ THIS BEFORE CONCLUDING FIX-A DEGRADED ANYTHING. FIX-A did NOT create the permanent
s_gap wedge under a permanent ToT shock -- it UNMASKED one, and the masking is measured:
FEER leg at the old REGIME=0 x4.44 gain : s_gap end +0.0538%
FEER leg at FIX-A's gain (/4.44)        : s_gap end +0.0868%
FEER leg switched OFF (alpha_s_nfa = 0) : s_gap end +0.1134%
Monotone in the leg's strength, and LARGEST with the leg gone. The wedge is therefore produced
by the OTHER s_gap legs and the over-strong FEER stabiliser was suppressing ~60% of it. That
also retires a claim: the T9 (2026-07-04) note above says the nfa_bar re-plumb CLOSED the FEER
seam so "s_gap reverts under eps_tot_perm too". It reverted because the stabiliser was strong
enough to hide the residual, not because the seam closed. The seam is OPEN and is now its own
register item -- the unmasked wedge belongs to alpha_s_pi / alpha_s_rlong / alpha_s_uip, each
of which still carries the branch's 1/(1-rho_s) = 4.44x on a permanent driver.
WHY EXEMPT-AND-PIN RATHER THAN WIDEN frev: identical reasoning to the yhat_au pair above --
this is the only PERMANENT shock in nm_shocks, a permanent level wedge in a gap is an
architectural property rather than an instability, and stationarity is verified INDEPENDENTLY
and exactly (max|eig(T)| = 1.000000, no root above unity). frev = 0.10 is NOT widened; the
mis-specified reversion test is replaced by a RATCHET on the quantity that actually matters.
Per the 2026-08-09 lesson recorded above -- a ratio ratchet can fire from either end, and here
the denominator legitimately HALVED (peak +1.207% -> +0.632%) -- the pin is on the ABSOLUTE
TAIL, not on the ratio.
★★★ RETIRED 2026-08-11 WHEN R1 LANDED. The pair {'eps_tot_perm','s_gap'} now passes the
ORDINARY reversion test on its own merits (|end| = 0.0000%, rev = 1), so the exemption and its
absolute pin have nothing left to do. Set to a non-matching pair so `exempt_s` never fires and
the pair falls through to `ok = mag_ok && revert` like every other row. This is a TIGHTENING,
not a re-pin: an exemption is REMOVED and the standard frev = 0.10 test restored.
WHY IT CLOSED: R1 makes the alpha_s_rlong leg read i_10y_eh NET OF cp_gap. cp_gap was the ONLY
permanent component in that composite (measured: pv_i and tp both terminate at exactly 0), and
that leg was the whole wedge -- +0.1117% of it, 131%, against the FEER leg's offsetting
-0.0263%. With the driver gone every leg terminates at zero individually, so the closure is
STRUCTURAL rather than a cancellation. The 2026-08-11 attribution also RETIRED the hypothesis
recorded below (that the wedge was the branch's 4.44x on alpha_s_pi / alpha_s_uip): both of
those legs measured EXACTLY ZERO, and both FORWARD regimes -- which carry no rho_s at all --
left a wedge of the same order and the OPPOSITE sign. research/blocks/trade_fx/sgap_wedge_2026-08-11/.

## NM_SGAP_END_PIN_TOL

*parameter. Lifted 2026-08-12 from `dynare/gates/check_bk_var.m` pre-lift L175.*

re-pin deliberately, same procedure as NM_END_PIN.
⚠ PROVENANCE OF 0.0868 -- WRONG HORIZON, INSIDE TOLERANCE (measured 2026-08-11, 1.-35 attribution).
0.0868 is the Q200 value. THIS GATE reads s(end) with Hn = 400, where the path has drifted to
0.0854. The pin was taken from diagnostics/m7_feer_ecform.m, which runs H = 200 -- and which also
builds its transition from oo_.dr.ghx rather than this gate's T = -(J0\Jm1). |0.0854-0.0868| =
0.0014 vs tol 0.010, so the leg PASSES and nothing is broken; recorded so the next re-pin uses
the gate's own object at the gate's own horizon. diagnostics/m7_rlong_trace.m reproduces both
numbers side by side. research/blocks/trade_fx/sgap_wedge_2026-08-11/FINDINGS.md 2.1.

⚠⚠ AND THE ATTRIBUTION NOTE ABOVE IS NOW SUPERSEDED BY MEASUREMENT. "The wedge belongs to
alpha_s_pi / alpha_s_rlong / alpha_s_uip, each of which still carries the branch's 4.44x" is
WRONG on two counts. (i) alpha_s_pi and alpha_s_uip contribute EXACTLY ZERO at the terminal
(pv_i_uip and all 16 belief states terminate at 0 -- the companion is insulated and stationary,
so it cannot hold a permanent component); the wedge is alpha_s_rlong (+0.1117%, 131%) net of the
FEER leg (-0.0263%). (ii) the 4.44x AMPLIFIES but does not CAUSE: both FORWARD regimes, whose
branch carries no rho_s term at all, leave a wedge of the same order and the OPPOSITE sign
(HYBRID -0.0925%, full-MCE -0.0462%). Traced: the alpha_s_rlong composite terminal IS i_10y_eh,
and i_10y_eh = pv_i(0) + tp(0) + cp_gap(-0.012568) -- i.e. the SOVEREIGN PREMIUM, which a
permanent ToT boom compresses by 5.0bp annualised via the fiscal stocks. See FINDINGS.md 4 for
why that reaches s_gap with the wrong sign, and 5 for the expectations-hypothesis failure that
explains the cross-regime sign flip.
0.1761 -- 2026-08-11, BOP-1 ADOPTED (chi_nfa_i net-interest leg in inc_out_gap).
THE METRIC FIRED FROM ITS NUMERATOR THIS TIME, AND ONLY JUST: end -0.0286% ->
-0.0290% (+1.4%), peak -0.1648% -> -0.1647% (flat). The 2026-08-09 lesson above
worked exactly as designed -- NM_END_PIN, the absolute tail this ratchet exists to
watch, is UNMOVED at 0.029 and PASSES (tol 0.006), so the ratio is re-pinned on its
merits with the meaningful quantity still ratcheted. Interest now accrues on the
permanent NIIP deterioration a permanent ToT shock leaves behind, which is a real
(and correct) permanent hold; it is simply a tiny one.
0.1376 -- 2026-08-11, M7 FIX-A LANDED. Fired from BOTH ends and DOWNWARD, which is the
good direction: |end| -0.0290% -> -0.0249% (the permanent hold a permanent ToT
shock keeps on output SHRANK) and |peak| -0.1647% -> -0.1807% (the transitory dip
deepened). Cutting the FEER leg's REGIME=0-only 4.44x accumulation removes part of
the permanent RER wedge a permanent ToT shock was leaving behind, so less of it
survives to Q400. NM_END_PIN also improves and still PASSES (0.0249 vs pin 0.029,
tol 0.006). Re-pinned; NM_END_PIN left at 0.029 deliberately -- it is a shrink-only
tail watch and 0.0249 is inside it, so tightening it here would be gratuitous.
0.1864 -- 2026-08-11, R1 LANDED. Fired from BOTH ends: |end| -0.0249% -> -0.0337% and
|peak| -0.1807% -> -0.1807% (flat). Removing cp_gap from the FX leg removes an
appreciation channel that was partly offsetting the permanent ToT effect on
output, so slightly more of the shock survives to Q400. NM_END_PIN (the absolute
tail, the quantity this ratchet exists to watch) is 0.0337 vs pin 0.029, tol
0.006 => PASSES WITHOUT WIDENING, so it is deliberately LEFT AT 0.029: it is a
shrink-only watch and raising it here would loosen the guard to fit a change.
0.1988 -- 2026-08-11, XM-T2/T3 LANDED (W6). |end|/|peak| 0.1864 -> 0.1988 and |end|
0.0337% -> 0.0417%. RE-PINNED DELIBERATELY, and this one is a REAL PROPERTY
CHANGE, not a numerical drift -- read the adjudication before touching it.
WHAT CHANGED: the trade targets now read a PERSISTENT relative price instead of
the stationary RER gap. So a PERMANENT ToT improvement now produces a permanent
real appreciation (s_bar), hence a permanent competitiveness loss, hence a small
permanent hold on the output gap. That is Dutch disease with a permanent real
channel -- which every comparator has and AUSPAC did not (register 1.-32).
WHY IT IS ACCEPTED RATHER THAN TUNED AWAY: theta_rer_com = 0.214 was calibrated
as 'the measured value at which a permanent ToT shock is REAL-NEUTRAL', so the
obvious alternative is to re-tune it and restore neutrality. That is REFUSED,
because on 2026-08-11 theta_rer_com was independently CORROBORATED on BIS
effective rates -- -0.1980 (t -5.55) narrow and -0.1954 (t -6.41) broad, putting
0.214 just 0.45 and 0.6 se away. Re-tuning it to hit a neutrality target would be
imposing a STYLISED FACT against a SIGNIFICANT ESTIMATE, which is the one thing
the 2026-06-14 lesson forbids. The estimate wins; exact real-neutrality of a
permanent ToT shock is retired as a model property and recorded as such.
SIZE: 0.0417%% of GDP held permanently from a 10%% PERMANENT ToT shock -- 4bp.
Tolerances NOT widened (0.010 and 0.006 both unchanged).

## NONMON

*parameter. Lifted 2026-08-12 from `dynare/gates/check_bk_var.m` pre-lift L61.*

--- G1 + S2.0: NON-MONETARY shock coverage at ECONOMIC normalisation (feature-flagged; OFF default) ---
S2.0 (2026-06-08): shocks are scaled to POLICY-RELEVANT sizes (the gen_var_irf_charts.m convention:
impulse = R(:,j)*target), so "in-band" means "the IRF to a STANDARD shock is economically sane" —
NOT the earlier arbitrary 1-std detector. Targets: eps_g=1pp govt spending, eps_pcom=10% commodity,
eps_q=1pp domestic demand, eps_q_us=1pp foreign demand, eps_wdr=1pp world demand. Bands are economic:
a single standard shock should not move the output gap >2% or the AUD(RER) gap >6% (cf. 100bp monetary
moves yhat_au ~1.4%). The blow-up at economic scale: 1pp govt -> yhat_au +72.9% (legacy). MAGNITUDE is
the binding signal (gaps revert at max|eig(T)|=1.0); reversion kept as a secondary stationarity guard.
Gap-target set ONLY (never the I(1) levels ln_x_level/ln_m_level/ln_wdr/nfa_gdp). Stage 1 ships OFF.
T9 (2026-07-04 industry-PAC audit): non-monetary coverage now ON BY DEFAULT -- the monetary-only
gate was exactly the blind spot the VAR-dl variant fell into (demand/fiscal/commodity blow-ups
passed the gate). Set NONMON=0 to opt out (legacy bit-identical mode).

## N_iad_ne

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2245.*

N_iad_* are THE unit-elasticity pin (principal's ruling 2026-08-07): dividing the weights by
N forces each twin's uniform-growth response to exactly 1, so a uniform demand expansion moves
imports one-for-one and the long-run import penetration ratio is CONSTANT unless relative
prices move (gamma_m_*). Any mu re-derivation preserves this structurally; what mu's choose is
only the ALLOCATION of the fixed uniform-move import budget (w_m) across legs. Package A puts
that allocation on the AU I-O import contents; the blended per-leg covers land at 0.94–1.02 of
their I-O targets (measured: static_leg_cover.py after compile), the residual dispersion being
the energy twin's French allocation and the ig proxy above.

## SUB

*parameter. Lifted 2026-08-12 from `dynare/gates/check_nl.m` pre-lift L175.*

============================================================================================
W1.M11/M6: representative shock subset (headline set + eps_wdr per the closure-stress
session's kappa_xq flag) at H=200 (unit-root-safe pin-convention horizon), sigma-framed.
============================================================================================

## VINTAGE

*parameter. Lifted 2026-08-12 from `dynare/pins/repin_irf.m` pre-lift L49.*

VINTAGE stamps the pin file's own date. It used to DEFAULT to the literal '2026-07-25', which
made a plain `repin_irf` run silently REGRESS the header of a newer file: the 2026-08-04 Tier-1a
re-pin only carried the right date because that session happened to export AUSPAC_PIN_VINTAGE,
and the next plain run stamped 2026-07-25 over freshly-computed 2026-08-04 numbers. A vintage
label that can disagree with the run that produced it is exactly the staleness hazard CLAUDE.md
names as this project's dominant failure mode, so the default is now the RUN date. The env
override is retained for deliberate back-dating (e.g. reproducing an old vintage).

## ca_gap
*block. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L3680.*

⚠ LOAD-BEARING INVARIANT (learned the hard way, 2026-08-11): nfa_bar's autoregressive coefficient
MUST equal nfa_gdp's. The FEER leg in s_gap reads the DIFFERENCE (nfa_gdp - nfa_bar), and under a
PERMANENT commodity shock each side converges to its own flow/decay ratio; the difference is only
well-behaved when the two decays are identical. Adding the chi_nfa_i interest leg to nfa_gdp alone
left nfa_bar decaying at theta_nfa while nfa_gdp decayed at theta_nfa - chi_nfa_i*(i_ss+tp_ss)/100,
and that mismatch alone moved the eps_tot_perm terminal s_gap response from +0.049% to +1.058% (21x)
and flipped the terminal yhat_au sign — check_bk_var fxphase and nonmon both FAILED. It is also the
right economics: an equilibrium net foreign position pays interest on the equilibrium debt exactly
as the actual one does. If either decay is ever edited, edit BOTH.

## i_dep
*block. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L4350.*

household DEPOSIT/savings rate: cash/long blend + below-cash spread, AR(1) repricing.
XM-F 2026-08-10, DISCLOSED: ECB-MC's deposit spread DE_HH_SL_DEP is cyclical (eq.49) and its
deposit rate is one of the six composite lending rates; spread_dep here is a CONSTANT and
omega_dep/rho_dep/spread_dep are all unestimated. Not testable — there is no AU retail
deposit-rate series in the repo (RBA F4 absent; DATA_DICTIONARY row 177 records that i_dep
is synthesised in-model, with no source file). Pulling RBA F4 is the prerequisite for ever
estimating this leg; until then the three parameters stay calibrated-disclosed.

## ln_QN_gc_target
*block. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L3901.*

STAGE P: the govt-CONSUMPTION target tracks the potential output of the services government
PROVIDES (w_nm_g = 57.7% of G's VA content is non-market), not aggregate potential. SS = g_g
either way, so the G/Y long run is preserved; the two rules differ only for COMPOSITION shocks.

## ln_wdr
*block. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L3704.*

P3 (2026-08-08, trade F1/F2): ln_wdr is now MEASURED — "demand addressed to Australia" (export-weighted
partner import volumes, market-share rotation inside the weights so beta_x=1 stands), built to 2026Q1 in
data/wdr_observable_q.csv (builder data/build_wdr_observable.py; memo research/cross_model_comparison_
2026-08-08/phase0/wdr_observable.md). The observable maps to DEVIATIONS (demeaned dln): the BGP tie
g_world=g_y stands (measured drift 1.251%/q vs 0.75 — the gap is AU-market growth vs AU GDP, absorbed in
the demeaning, NOT in eps_wdr). eps_wdr stderr re-calibrated to the measured std (shocks block). Panel/
varobs integration + the cn_gap export leg are P5 items (estimation infrastructure). ln_wdr stays
MP-exogenous (monetary bit-identity).

## p_M_ne_star_level
*block. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L3823.*

Non-energy import deflator: two-step ECM toward a cointegrating LEVEL target embedding the FX-bearing
competitors' price. Permanent under eps_pcm_f; transitory under eps_i (neutrality holds).
⚠ CORRECTED 2026-08-11 (PPPANCHOR): eps_e_lvl was listed here as a PERMANENT driver. It is not
one any more -- the FX-side anchor unwinds it, so this target is transitory under eps_e_lvl too.
That is precisely the defect register 1.-32 registered: a permanent NOMINAL FX shock used to
leave this relative price permanently moved (+5.5403 pp terminal; now 0.0000, half-life 29q->7q).

## p_food_star_level
*block. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L4169.*

===== XM-Q (2026-08-09, principal-authorised §1.-28 deferral 1): the two LIVE CPI
sub-components get the LEVEL ERROR-CORRECTION that ECB-MC gives every HICP component.
The old pair were contemporaneous inflation-rate reduced forms with no level anywhere, so
nothing in them could respond to a PERMANENT price-level shift: a permanent world energy
price move re-levelled the AU energy CPI by delta_energy_pm = 0.066 of the move, on an
insignificant coefficient (t = 0.51, R2 = 0.048), against automotive fuel alone being ~48%
of that basket. The seasonal-dummy re-estimation had already ruled out the data treatment
as the explanation (results_cpi_components_seasonal.txt: it moves the coefficient by
-0.0006), which left the SPECIFICATION, which is what this replaces.
FORM = ECB-MC wp3119 eq.40/41 (target) and eq.43/44 (short run), with the short-run cost
composite written as Delta(target). That is not a shortcut: it makes dynamic homogeneity
EXACT BY CONSTRUCTION and forces the short-run pass-through to equal the long-run weight,
so the component can never overshoot its own target. A first draft put the whole
non-inertia weight on the external leg and did overshoot.
ESTIMATED, two-step Engle-Granger, house convention:
data/pac_blocks/estimate_cpi_ecm_and_pic_lag.m -> results_cpi_ecm_and_pic_lag.txt.

## pac_expectation_pac_ib_m
*block. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L3008.*

MINING-investment PAC expectation (Route B1, 2026-06-25): forward-looking discounted expected growth of the
mining-inv target ib_m_hat. The frozen belief-VAR h-vector (REGIME 0/2) correctly discounts the MEAN-REVERTING
commodity cycle (loads on dln_pcom/pcom_gap/ib_m_hat); the analytical form used by pac_ib_nm would mis-forecast it.

## pi_ib
*block. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L3855.*

XM-Q (2026-08-09, principal-authorised §1.-28 deferral 2): + the OWN LAG rho_pc. This is
register §4.8's OWN closing recommendation, taken up after its import-side Koyck remedy was
ruled DO-NOT-LAND: "settle 'import pipeline or pi_c persistence?' FIRST -- a pi_c own-lag
would at least be identified, off the domestic leg where the data are strong". It is:
rho_pc = 0.6609 at t = +17.02 (0.6866, t = +17.06 post-1993), the largest t-statistic in
the price block. §5.34(b) is why it matters -- "phi_pc is not separately identified from
consumer-inflation persistence, AND THE MODEL HAS NEITHER". The model now has the one of
the two that the data can actually identify.
⚠ SCOPE: omega_pc, b_sr_pm and the import leg are UNTOUCHED. §4.8 rules all three out of
bounds ("do not edit au_pac.mod's pi_c equation to explore this" applies to the IMPORT-side
remedy it was closing; "do not fix ERPT by touching b_sr_pm"), and this pass complies:
nothing here changes the LONG-RUN import content, only the speed at which the whole
composite reaches consumer prices. Homogeneity is exact (rho + (1-rho) = 1).

## rp_k
*block. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L3452.*

P6 (2026-08-08, investment F2): expected capital-gains state — a one-quarter relative-price surprise is
not an expected capital gain, but uc_k feeds rKB_hat at gain a_rKB_uc=60, so raw pass-through injected
pure quarterly price noise into the investment target. Every reference model filters this term; AUSPAC
passed it through raw. Backward AR smoother (rho_cg=0.85, ~4.6q half-life), SS-neutral: at SS
pi_ib=piQ_dom=pi_ss_au so cg_k=0, i.e. uc_k_ss is unchanged and no re-derivation is needed.
XM-B3 (2026-08-09): the relative price of business capital goods, as a LEVEL. Both legs of
the user cost (the capital gain below and the level term above) now read ONE index — the
level and the growth of the same relative price were previously measured against two
different deflators. pQ_level_nm (non-mining MARKET VA price) is the correct denominator for
the non-mining business CES FOC, and it preserves P6's stated motive: mining is excluded, so
a ToT windfall still cannot spike the user cost (it excludes dwellings/non-market too).
STATIONARY by the model's own construction: pi_ib error-corrects to
p_IB_star_level = omega_pib*pQ_level_nm + (1-omega_pib)*p_M_level at b_ECM_pib=0.07 (:3148),
so rp_k -> (1-omega_pib)*(p_M_level - pQ_level_nm), the real import price. SS = 0 (both are
SS-0 log-deflator levels), percent-class.

## w_G_res
*block. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L4120.*

P1 (2026-08-08): EXACT resource decomposition of the (w_G, tau_G) subsystem — deviation-form twin pair
replicating w_G's and tau_G's own laws under the resource-revenue forcing ALONE (b_G_res = -tau_G_res
+ rev_res_gap/100; cyclical and service legs belong to the non-resource part). The model is linear, so by
superposition (tau_G - tau_G_ss - tau_G_res) is exactly the non-resource-driven part of the transfer rule —
zero permanent component under permanent commodity shocks. Purpose: the tr_H tau_G leg reads that netted
object, so the debt-stabilising transfer rule reaches households only for NON-resource fiscal positions,
respecting the closed non-recycling ruling (windfalls accrue as debt reduction, not household transfers —
results_tot_fiscal_channels.txt t=-1.1/-1.3). A one-shot -kappa*w_G_res netting was tried and over-nets
(tau_G's rho_stab_1 smoothing lags the stock): check_bk_var showed eps_tot_perm yhat_au end -0.317% permanent.
⚠ If P2 replaces w_G's smoothing law with the debt identity, this pair must mirror the new law exactly.

## repin_irf.m — regime-ordering guard

*block. Lifted 2026-08-12 from `dynare/pins/repin_irf.m` pre-lift L280.*

XM-F 2026-08-10: this guard had been firing UNCONDITIONALLY and was therefore dead. It
tested VAR-shallowest < MCE < HYBRID, an ordering the model has not had since the
2026-08-08 theta-zero closure made MCE the SHALLOWEST regime (register §11.1, ratified
with a tested mechanism: chi_i10y_pv prices the expected gap path, which is model-
consistent at MCE and belief-literal at R0/R2). The banner is present in the committed
2026-08-09 pin file, so at least two promotion cycles read "ORDERING CHANGED" and moved
on -- exactly the superseded-tool-that-still-runs hazard. Restated against what §11.1
actually ruled: MCE is shallowest; VAR and HYBRID rank below it and may swap (they did,
between the 2026-08-08 and 2026-08-09 vintages, without a ruling). The guard now asserts
the RULED part and reports the unruled part instead of collapsing both into one alarm.

## a1_i

*parameter. Lifted 2026-08-12 from `dynare/aux/aux_business_inv_nm.mod` pre-lift L59; `dynare/aux/aux_consumption.mod` pre-lift L54; `dynare/aux/aux_employment_nm.mod` pre-lift L53; `dynare/aux/aux_housing_inv.mod` pre-lift L50; `dynare/aux/aux_pQ_nm.mod` pre-lift L71.*

Fix-C (2026-06-23) GE/peer-persistence belief rate: MONOTONE AR(1) at rho=0.85 (a1_i; a2_i=0, the i_gap_lag
state is retained but INERT -- kept for optional future AR(2)/cyclical re-activation). PEER-CONSISTENT
(MARTIN 0.7 / FR-BDF 0.93 range), RETIRING the lambda_i=0.1 detune. The rate-PV is bounded by the (1-beta_uip)
NORMALIZED pv_i_uip weight (build_pv_var), not by detuning. pv_i 0.003->0.136 -> term structure RESPONDS.

Fix-C (2026-06-23) GE/peer-persistence belief rate: MONOTONE AR(1) at rho=0.85 (a1_i; a2_i=0, the i_gap_lag
state is retained but INERT -- kept for optional future AR(2)/cyclical re-activation). PEER-CONSISTENT
(MARTIN 0.7 / FR-BDF 0.93 range), RETIRING the lambda_i=0.1 detune. The rate-PV is bounded by the (1-beta_uip)
NORMALIZED pv_i_uip weight (build_pv_var), not by detuning. pv_i 0.003->0.136 -> term structure RESPONDS.

Fix-C (2026-06-23) GE/peer-persistence belief rate: MONOTONE AR(1) at rho=0.85 (a1_i; a2_i=0, the i_gap_lag
state is retained but INERT -- kept for optional future AR(2)/cyclical re-activation). PEER-CONSISTENT
(MARTIN 0.7 / FR-BDF 0.93 range), RETIRING the lambda_i=0.1 detune. The rate-PV is bounded by the (1-beta_uip)
NORMALIZED pv_i_uip weight (build_pv_var), not by detuning. pv_i 0.003->0.136 -> term structure RESPONDS.

Fix-C (2026-06-23) GE/peer-persistence belief rate: MONOTONE AR(1) at rho=0.85 (a1_i; a2_i=0, the i_gap_lag
state is retained but INERT -- kept for optional future AR(2)/cyclical re-activation). PEER-CONSISTENT
(MARTIN 0.7 / FR-BDF 0.93 range), RETIRING the lambda_i=0.1 detune. The rate-PV is bounded by the (1-beta_uip)
NORMALIZED pv_i_uip weight (build_pv_var), not by detuning. pv_i 0.003->0.136 -> term structure RESPONDS.

Fix-C (2026-06-23) GE/peer-persistence belief rate: MONOTONE AR(1) at rho=0.85 (a1_i; a2_i=0, the i_gap_lag
state is retained but INERT -- kept for optional future AR(2)/cyclical re-activation). PEER-CONSISTENT
(MARTIN 0.7 / FR-BDF 0.93 range), RETIRING the lambda_i=0.1 detune. The rate-PV is bounded by the (1-beta_uip)
NORMALIZED pv_i_uip weight (build_pv_var), not by detuning. pv_i 0.003->0.136 -> term structure RESPONDS.

## a_c_pv

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L4991.*

XM-C1 (2026-08-09): the "disclosed divergence" logged in the F3 block above is now CLOSED. a_c_w
multiplies (wealth_gap - yh_inc_agg), not wealth_gap, so the target is homogeneous of degree one in
(income, wealth) jointly — the ECB-MC OCOR identity, which anchors on TOTAL WEALTH and writes every
income leg as a tilt against it (eta_D = 1 - Sum_j beta_j by construction; ecb-mc.pdf p.70 code and
eq.6/Table 1, ECB-BASE eq.5 + Table D.1 where eta_T+eta_P+eta_D+eta_L = 1.001). AUSPAC anchors on
income instead because ITS wealth object is a stationary gap while ECB-MC's TWR is I(1) — the two
forms are the same equation rearranged, and the income anchor is what keeps a_c_y = 1 doing the
trend absorption the 0.7613 residualisation broke. eta_D LEVEL check: a_c_w = 0.1193 against the
family's eta_D = 0.078 (ECB-BASE), 0.080/0.037/0.183/0.081/0.081 (ECB-MC DE/FR/IT/ES/NL) — AUSPAC
sits above the euro-area centre and inside the country spread, appropriate for an owner-occupier
economy. NOT re-estimated here (weakly identified; calibrated to the RBA housing-wealth MPC).

## a_c_w

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L4944.*

OCOR consumption-target propensities. XM-C4 (2026-08-09): the four now SUM TO ONE and carry the
family's own relative ordering, replacing the small stability-driven loadings of A2 stage 2.

WHY THE OLD LOADINGS WERE SMALL, AND WHY THAT REASON IS GONE. Until P1 the three income legs were
ADDITIVE (beta_cj*x_j with nothing netted), so any income gap moved the target one-for-one on top of
the production base — the consumption->output amplifier the A2 note warned about, which is why they
were calibrated at 0.03/0.02/0.0 x 2.3866 = 0.0716/0.0477/0. P1 F3 rewrote them in RECOMPOSITION form
(x_j - yh_inc_agg) and XM-C1 brought wealth in, so a BALANCED income+wealth move now nets to zero and
only recompositions bite. Re-measured on that form, the fragility is gone: C21 at beta_cl = 0.80 —
the value the 2026-06-19 scoping rejected — returns hump +0.032% R0 / +0.038% R2 against the 0.25%
threshold and PASSES both regimes (research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_results.txt,
2026-08-09 run). The constraint that set these values was an artefact of the additive form.

THE VALUES. Relative ordering imposed from ECB-MC Table 1 DE (eta_L 0.537, eta_T 0.286, eta_P 0.098;
ECB-BASE Table D.1 agrees at 0.545/0.271/0.107, and the ECB-MC country spread is narrow), rescaled by
(1 - a_c_w)/(0.537+0.286+0.098) = 0.9562 so that eta_L + eta_T + eta_P + eta_D = 1 EXACTLY with
AUSPAC's OWN wealth MPC held fixed. That is the ECB-BASE/ECB-MC adding-up constraint (eq.5 / eq.6:
"by construction, eta_T + eta_P + eta_D + eta_L = 1") satisfied on Australian wealth evidence rather
than on Europe's. IMPOSED, not estimated, and deliberately so: FR-BDF wp736 p.54 fn.45 records that
estimating differentiated propensities freely produced "nonsensical estimates" and they reverted to a
single aggregate propensity; ECB-BASE's own eta_P (0.107, se 0.083) and eta_D (0.078, se 0.067) are
individually insignificant and are kept because adding-up requires them. Doctrine: impose theory
targets, estimate speeds, calibrate only where unidentified — and this is disclosed as imposed.
Ordering sanity: labour >> transfers > property > wealth, matching all of ECB-BASE, ECB-MC and the
old AUSPAC shape.
Not promoted to belief states -> documented seam, no h_pac_c regen.

## a_c_y

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L4938; `dynare/au_pac.mod` pre-lift L4975.*

a_c_y: assigned below with the F3 recomposition-form block (P1 2026-08-08) — kept at 1.0, trend-absorption constraint.

F3 adding-up (P1, 2026-08-08): income homogeneity is imposed in RECOMPOSITION FORM, not by cutting the
aggregate propensity. ⚠ a_c_y = 1 is LOAD-BEARING FOR TREND ABSORPTION and must stay 1: under a permanent
output shift the category gaps (wt_H/tr_H/prop_H, wealth_gap) all REVERT to zero — only the I(1)-capable
production base carries the permanent income level, so consumption tracks permanent income one-for-one
only at a_c_y=1. The residual-derivation variant a_c_y = 1-Σbeta-a_c_w = 0.7613 was implemented and
REJECTED by the gate: permanent demand shortfall 0.24·B, eps_wdr yhat_au end -0.014% non-reverting
(check_bk_var, 2026-08-08). Instead the tilts in c_hat read (x_j - yh_inc_agg) — netted against the
share-weighted income aggregate — so a balanced transient income rise adds ZERO tilt (Sum(eta)=1 on the
transient budget) while pure recompositions still tilt by relative propensity. [SUPERSEDED 2026-08-09,
XM-C1: wealth USED to sit outside the transient budget — a disclosed divergence — and now does not;
a_c_w multiplies (wealth_gap - yh_inc_agg) and the ECB-MC OCOR adding-up is complete. See the a_c_pv/a_c_w
block below.] Full post-mortem: research/comparators/cross_model_comparison_2026-08-08/phase0/adding_up_derivation.md
+ P1_SPEC.md addendum.

## a_c_yh

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L4942.*

a_c_yh: assigned below with a_c_y (F3 block, P1 2026-08-08) — kept at 1.0.

## a_ih_y

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L5037.*

⚠ DISCLOSED DIVERGENCE (XM-F8, 2026-08-09): the ANCHOR is ln_Leff_cyc — effective labour
supply (pop x participation x hours x (1-u*) x lambdaN) — not output and not permanent
income. ECB-BASE eq.17 anchors on OUTPUT with the elasticity imposed at 1 ("+ y_t"),
ECB-MC on log(YER), FR-BDF eq.66/36 on PV(y_H), the SAME permanent-income object its
consumption target uses. Since XM-C3 made AUSPAC's consumption target read pv_yh, there
is now a symmetry argument for doing the same here. Anchoring the desired dwelling stock
on effective population is defensible on its own terms — arguably the more natural
long-run driver for housing specifically — but it IS a divergence and is recorded as one.
XM-H3 (2026-08-09): the housing Tobin-Q split. AUSPAC wrote ONE parameter on
(existing price - new-housing cost), i.e. equal and opposite coefficients. FR-BDF estimates the two legs FREELY and its
data rejects that restriction decisively: wp736 eq.66 / update eq.36 give gamma_1 = -2.2 (s.e. 0.11) on the NEW-housing
deflator and gamma_2 = +0.55 (s.e. 0.036) on the EXISTING-housing deflator — same signs as AUSPAC's restriction, but a
FACTOR OF FOUR apart. Economically: building is expensive (new-price up -> build less) and existing houses are valuable
(existing-price up -> build more), and the construction-cost leg dominates, so a general housing-price inflation that
lifts BOTH prices REDUCES housing investment. The 4:1 ratio is IMPOSED from FR-BDF; the SCALE is carried over unchanged
from the retired b_ph_ih (implied LR elasticity 0.144 on the existing-price leg), so this pass changes the SHAPE of the
relative-price channel without re-sizing it. Both legs remain an order of magnitude below FR-BDF's absolute levels — a
disclosed divergence, not closed here. Calibrated-disclosed, per doctrine (impose theory, disclose calibration).

## a_rKB_CIT

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1037.*

XM-B6 (2026-08-09): a_ib_CIT = -0.011 DELETED — declared, assigned, and referenced by no
equation in au_pac.mod or aux_business_inv_nm.mod (its own comment said so). Dead since the
"21 dead params" sweep of 2026-07-28 missed it.

## a_rKB_uc

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1041; `dynare/au_pac.mod` pre-lift L5020.*

a_rKB_uc: XM-B2 (2026-08-09) — no longer a free constant here; DERIVED from rho_rKB_aux and
uc_k_ss further down (search "XM-B2"), because it is a log-linearisation constant, not a taste.

XM-B2 (2026-08-09): a_rKB_uc is a LOG-LINEARISATION constant, not a free calibration. Every
reader of rKB_hat treats it as the LOG user cost — ib_hat and the PAC both carry -sigma_nm*rKB_hat
(FR-BDF wp736 eq.63, "-sigma*log rKB"), and dln_ib_star_bar carries -sigma_nm*Delta rKB_hat. For
that reading to hold, the LONG-RUN gain of rKB_hat on uc_k_gap must be 1/uc_k_ss:
a_rKB_uc/(1-rho_rKB_aux)/100 = 1/uc_k_ss  =>  a_rKB_uc = 100*(1-rho_rKB_aux)/uc_k_ss = 33.875.
The old free value 60.0 made the target see 1.771x the true log-user-cost movement. Same class of
defect P6 fixed for the CIT leg (alpha_CIT free 0.02 -> structural uc_k_ss/(1-tau)); the MAIN leg
was left free. TWINNED WITH XM-B1: the two errors currently offset (measured LR d log K/d log UC
= -0.812 today vs the structural -0.826; B1 alone gives -1.462, B2 alone -0.458, B1+B2 -0.8255).
Either alone moves the long-run rate channel by +77%/-45%; together the change is +1.7%.
Assigned AFTER rho_rKB_aux (above) and uc_k_ss (:1863) — order matters.

## a_to_ph

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L5184.*

NOT supported on true counts (t~-0.5, 2026-07-24); B11's OTC-VALUE support was proxy
contamination (the OTC value mechanically embeds prices). Stays CALIBRATED.

## alpha_CIT

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L5168.*

d(uc)/d(tau) = uc/(1-tau) => per-unit loading uc_k_ss/(1-tau_CIT_ss) = 3.53 on the
FRACTION-class tau_CIT_gap (unit class established: 0.01 = 1pp; a 1pp CIT rise lifts
the %/q user cost by 0.035). Replaces the free 0.02, which was ~180x below the
structural value (decorative). Simple-Jorgenson caveat: ignores depreciation-allowance
offsets z (full expensing would reverse the sign) — UPPER BOUND, disclosed. Derived
AFTER uc_k_ss (:1846) — assignment order matters.
Credit/DSR block (AU-estimated, endogenized).

## alpha_c_w

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L5245.*

keeping both would double-count. SR term kept in the equation but zeroed for traceability.
XM-C5 (2026-08-09): THE LEVEL-GAP HAND-TO-MOUTH LEGS ARE RETIRED (b_HtM, b_HtM_tr, b_HtM_pr all -> 0).
Four independent reasons, converging:
(1) FORM. b_HtM*(wt_H_real_gap - yhat_au) is a LEVEL GAP inside a GROWTH equation. In steady state
0 = b0_c*(c_hat - c) + b_HtM*X gives c = c_hat + (b_HtM/b0_c)*X, i.e. a 0.32/0.2006 = 1.60x
LONG-RUN LEVEL effect of the income gap sitting OUTSIDE c_hat — exactly the thing the PAC
target exists to own. NO reference model does this: FR-BDF-update eq.35 uses Dlog(W_H+TG_H),
ECB-BASE eq.B.41 / ECB-MC eq.7 use theta*D(yh^L+yh^T), PEER-B hhblock:90 uses dlog(total income).
All three are GROWTH forms with no long-run level content.
(2) DOUBLE CARRY. Since XM-C2 the equation also carries alpha_c_wb in the family's growth form, so
AUSPAC held BOTH forms of the rule-of-thumb channel at 0.32 + 0.18, against a family theta of
0.10-0.36. FR-BDF REPLACED its proxy with the growth term; AUSPAC had added one alongside.
(3) AU EVIDENCE. b_HtM is insignificant in ALL 15 P5 specifications (|t_HAC| <= 1.01, wrong-signed
in 11) and in all four windows of the follow-up battery: +0.019, +0.026, -0.034, -0.018 with
|t_HAC| <= 0.72, against the imposed +0.32. Dropping it RAISES adjusted R-squared in EVERY
window (0.7650->0.7668 full, 0.7656->0.7675 to-2024, 0.2268->0.2319 pre-COVID, 0.3293->0.3344
ex-COVID) — it costs a degree of freedom and buys nothing.
(4) DOCTRINE. "Never impose a stylised fact against a significant estimate" protects alpha_c_wb
(significant in every window), not b_HtM (significant in none). Retiring moves TOWARD the
evidence; the 0.32 was a wp1044 import.
WHERE THE CHANNEL WENT, not lost: the LEVEL response of consumption to income composition now lives
in the TARGET at the family's own propensities (beta_cl/ct/cp, XM-C4), and the GROWTH response lives
in the short-run equation (alpha_c_wb, XM-C2). That is precisely the family's architecture — level in
c*, growth in Dc — instead of AUSPAC's previous both-in-both.
NOTE the "b_HtM = 0.32 ~ ECB-BASE's estimated theta" comparison recorded in earlier reviews is a
CATEGORY ERROR: ECB-BASE's theta multiplies a GROWTH term, b_HtM multiplied a LEVEL gap. Same number,
different object. Terms kept in the equation but zeroed for traceability (alpha_c_w/alpha_c_r pattern).
Artefact: research/blocks/households/consumption_followup_2026-08-09/results_x1_consumption_sr.txt

## alpha_pc_belief

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1257.*

⚠ DO NOT "FIX" THIS FROM estimate_cpi_phillips.m, which returns alpha_pc =
0.3826 (t=4.40) and looks like a 380x miss. It is not: that estimator enters
piQ_gap CONTEMPORANEOUSLY and a companion VAR must lag it (regressors have to be
predetermined). At the lagged timing the same coefficient is 0.0425 (t=0.51).
VA-price inflation passes into CPI WITHIN the quarter, not across it. The two
numbers are different objects; only the lagged one belongs here.

## alpha_pib

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1832.*

at data/pac_blocks/results_deflators.txt (pi_ib block, piQ gap: -0.0861, t=-1.71).
XM-P1: was -0.0861 (t=-1.71, insig, WRONG-SIGNED). Zero is the FAMILY value, not a
compromise: FR-BDF eq.82 has no value-added-price term in the business-investment
deflator at all. With it zeroed AUSPAC's four coefficients (own lag 0.474 / pi_Q 0 /
import 0.097 / anchor 0.429) reproduce FR-BDF's Table 4.7.4 (0.42 / - / 0.11 / 0.47)
to within rounding. LIVE since chi_rpk=1 (XM-B3). MEASURED, per leg, on a +1pp
eps_pQ_nm domestic cost push (research/blocks/prices/prices_deflators_2026-08-09/
XMP_per_leg_decomp.txt; the other four XM-P legs move rp_k/uc_k/dln_ib by
EXACTLY zero, so the attribution is unambiguous): the old sign made a domestic
COST PUSH make capital goods CHEAPER — pi_ib Q1 -0.0262, now +0.0339 — and so
deepened the fall in the relative price, rp_k Q1 -1.0505 -> -0.9889, Q4
-0.2464 -> -0.1662. ⚠ THE NET EFFECT ON uc_k RUNS THE OTHER WAY and the draft
claim here said otherwise: uc_k Q1 0.1295 -> 0.1219 and dln_ib Q3 -0.2708 ->
-0.2542, i.e. the user cost ends up LOWER and investment contracts LESS. The
reason is that uc_k reads the relative price TWICE with opposite signs — as a
LEVEL through chi_rpk*(uc_k_ss/100)*rp_k and as a CAPITAL GAIN through
-(1-delta_k)*cg_k — and at impact the cg_k leg dominates the chi_rpk leg by
about 5:1. So this fix is justified by the DEFLATOR being wrong-signed, which
it plainly was, not by a net investment gain; the net is small and flows
through cg_k. Recording it because the sign of a channel is not the sign of
its general-equilibrium effect, and this pass initially assumed it was.

## alpha_px

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1883.*

XM-P4 (SUPERSEDED SAME DAY by XM-R, see below): was imposed at (1-rho_px)*w_px_va =
0.9570*0.32, i.e. the short-run domestic-cost pass-through equals the LR VA weight
already imposed in p_X_star_level. AU is a commodity price-taker in ~2/3 of the
basket and a domestic-cost price-setter in the other third (education, tourism,
manufactures); the estimator's own free step-1 split is 0.2521/0.5163 => 0.328
normalised, which is what w_px_va=0.32 already encodes. b_sr_px (t=+27.31) carries
the commodity side and is untouched. FR-BDF eq.86 uses beta_0=0.89 on pi_Q.
export deflator: two-step EG ECM. AU is a commodity price-taker -> "competitors' price in AUD" is the world
commodity in AUD (p_oil_aud_level = world-USD commodity + e_level).

## alpha_s_nfa

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1601.*

FX competitiveness stabiliser: -alpha_s_nfa*nfa_gdp(-1) on s_gap (worse NFA -> weaker AUD -> stronger exports
-> trade balance -> NFA recovers). Calibrated small (unidentified on AU, like gamma_x); reversion-neutral.

⚠⚠ PAIRED WITH theta_nfa -- DO NOT EDIT EITHER ALONE. 0.002 -> 0.000844 (C2, 2026-08-11), moved
with theta_nfa 0.05 -> 0.025 along the locus that holds the FEER leg's sustained-flow gain fixed:
K = alpha_s_nfa / theta_eff = 0.000844/0.0182545 = 0.04624   (incumbent 0.002/0.0432545)
where theta_eff = theta_nfa - chi_nfa_i*(i_ss+tp_ss)/100. Rationale: the quotient is the object
with economic content (the long-run RER response to a SUSTAINED current-account flow), and neither
factor was ever estimated -- au_pac.mod:3552 already records that "Nobody selected 0.889; it is the
quotient of two independently-calibrated numbers, and alpha_s_nfa = 0.002 was never swept". Moving
theta_nfa toward the data alone would have multiplied that quotient by 2.4x by accident.

⚠ THE LOCUS IS NOT AN INVARIANCE, AND THIS WAS MEASURED, NOT ASSUMED. The partial-equilibrium
argument (each of nfa_gdp/nfa_bar converges to flow/theta_eff, so the terminal FEER contribution is
-alpha_s_nfa*dflow/theta_eff) FAILS here: eps_tot_perm drives pcom_bar, a RANDOM WALK, so the
forcing is I(1) rather than a constant flow, and s_gap feeds back through trade to tb_gap and hence
to nfa_gdp, so the accumulation is general-equilibrium. diagnostics/theta_nfa_c2_probe.m measures
the eps_tot_perm tail moving along the locus. The locus is the right one-parameter family to
search; it is not a conservation law. The binding tests are the gates.

### alpha_s_pi — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1512.*

⚠ alpha_s_pi IS NOT A PPP LEG, and the comment here called it one until 2026-08-11 (W4a).
It loads (pi_au_gap - pi_us_gap), a FLOW: an inflation-RATE differential, in gap form. A PPP
restriction is a statement about price LEVELS, so this leg error-corrects nothing and never did
-- it tilts the real gap while inflation differs, and stops the moment the differential closes.
The model's actual PPP anchor is lambda_ppp on e_level (below), which is a LEVEL relation with
unit coefficients, i.e. ECB-BASE eq.38's beta1=1/beta2=-1. NOT double-counting: one is a
transitory flow tilt on the stationary gap, the other the level anchor on the nominal rate, and
they act on different objects. Kept at its calibrated value; the name in the code is retained
because renaming it would churn the h_pac/pv literals for no behavioural gain.

## alpha_tr_tauG

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1422.*

The leg's LR content is tr-income elasticity = alpha_tr_tauG/tau_G_ss. FR-BDF can run
alpha=1 (all consolidation through transfers) because French transfers are 16% of GDP;
at Australia's tau_G_ss=0.065 the unit-alpha loop gain doubles and the model EXPLODES
(bisected: check_bk_var max|eig|=1.0088 at alpha=1, stable at the France vector — the
sole driver is tau_G_ss). alpha=0.40 reproduces France's proven loop gain exactly
((1-rho_tr)*0.40/0.065 = 3.08 vs FR-BDF's 3.125) and reads as: 40% of a fiscal
consolidation falls on household transfers, the rest on instruments households do not
directly consume out of.
RESTORED TO 0.40 on 2026-08-09 (XM follow-up 3b). [SUPERSEDED: this parameter was a
GATE-CONSTRAINED PLACEHOLDER at 0.05 from 2026-08-08 to 2026-08-09. At any meaningful
size (0.30-0.40 tested then, with and without the tr_H_fisc Ricardian netting) it pushed
the FULL-MCE 100bp CPI response past the nominal-plausibility bound (-0.156/-0.157 %/q
vs 0.15), whose headroom was already 99% consumed at the P1/theta baseline (-0.148).
That was recorded as a DESIGN TENSION needing a ruling, not a calibration.]
The ruling was not needed in the end: the tension was an artefact of where the nominal
headroom had been spent, and the XM consumption re-wiring returned it. C1 (wealth into
the adding-up) and C3 (the target reads permanent income) both DAMP, and C5 (retiring
the level-gap hand-to-mouth legs) removed a consumption->income->consumption loop that
was amplifying the NOMINAL side specifically. Measured at 0.40 on 2026-08-09: full-MCE
CPI -0.1376 %/q (8.3% of bound headroom left, against 0.6% on 2026-08-08); all three
regimes PASS; eps_tot_perm reversion holds at -0.025% end (gate rev=1), i.e. the
w_G_res/tau_G_res resource-netting twins still keep commodity windfalls out of the
transfer channel. Fiscal consolidation is now contractionary at the France-equivalent
loop gain, which is what the leg was designed to deliver.

## b0_blocks

*parameter. Lifted 2026-08-12 from `dynare/gates/check_pac_restrictions.m` pre-lift L104.*

---------- 6. b0 in (0,1) for every PAC-block error-correction speed (C5, 2026-07-11) ----------
AUDIT_FINDINGS.md Finding 5 / item iii: a mechanical sanity floor -- a mis-transcribed re-pin
(sign flip, decimal-point slip, or an accidental >1 speed) is a determinacy/plausibility bug the
cointegration-restriction checks above cannot see (they check RATIOS between two params, not the
params' own ranges). Covers all 6 PAC-block EC speeds (5 headline + the thin mining leg).

### b0_c — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/aux/aux_consumption.mod` pre-lift L103; `dynare/aux/aux_consumption_dd.mod` pre-lift L41.*

b_HtM DECLARATION REMOVED 2026-08-11. It was declared here at 0.32 and referenced by NOTHING in
this file -- the aux PAC host has no b_HtM leg -- so it never entered Phi and its removal changes
no h-vector. It was also stale: live b_HtM was RETIRED to 0 on 2026-08-09 (au_pac.mod, commit
04886fea). Resolves the wt_H_real_gap OPEN verdict in dynare/aux/zero_loaded_verdicts.txt.

b0_c pin (re-transcribed 2026-07-03, deep-review C2, ABS 5206 HH FCE A2304081W;
this file had been left at the pre-2026-07-03 value 0.2307 -- exactly the
drift AUDIT_FINDINGS.md Finding 5 flagged). See kappa_c_gn regen note below.

## b0_ih

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L4860.*

truncation ruled accidental; N=122, t=10.27; was 0.2974 t=3.88 N=70. kappa_pac_ih recomputes live.)
⚠ DISCLOSED DIVERGENCE (XM-F4, 2026-08-09): this is the largest housing EC speed in the
comparator set by a wide margin. Half-life 0.9 quarters, against ECB-MC IT 2.9, FR-BDF-update
5.9, ECB-BASE 6.6, ECB-MC ES 7.9 / DE 11.8 / FR 19.5 / NL 115, and FR-BDF wp736 12.0.
AUSPAC closes its housing gap inside a quarter where the family takes 3-20. It is a PROMOTED
AU ESTIMATE (t=10.27, N=122) and doctrine protects it — do NOT rewrite it toward the family
— but it is why the level-in-a-growth-equation legs repaired at XM-H3 had implied long-run
level effects as small as they did (a fast EC divides them down), and it should be defended
in prose rather than left to look like an oversight.

## b0_m_e

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2303; `dynare/au_pac.mod` pre-lift L2305.*

gamma_m_e DELETED 2026-08-11 (XM-T3, W6): the RER leg it multiplied is gone from ln_m_e_eq. Deleted, not zeroed.

(target - actual), so +0.11 here IS that estimate. The sign flip is the
convention, not an error -- checked 2026-08-06 while fixing b1_m_e below.
b1_m_e: AR(1) on lagged energy-import growth. CALIBRATED-IMPORTED from wp1044 Table 3.8.7
(beta1 = -0.38, s.e. 0.06), NOT estimated -- the repo holds no AU energy-import VOLUME series,
only a fuel PRICE index (abs_6457_mpi_fuels.csv), so the split cannot be estimated here. That
is the standing design choice recorded at estimate_trade_imports.m:7-9: energy is 5% of imports,
the AU aggregate OLS is assigned to the NON-ENERGY block, and the energy block takes wp1044
wholesale.
⚠ SIGN CORRECTED 2026-08-06, +0.38 -> -0.38. It had been compiled at +0.38 since the block was
written: a DAMPING term entered as an AMPLIFYING one, turning the AR multiplier 1/(1+0.38)=0.725
into 1/(1-0.38)=1.613, i.e. 2.2x on the energy block's cumulative response. This is a
TRANSCRIPTION error in an imported calibration, not an estimation decision -- wp1044 eq (111)
carries the term as +beta1*Delta m(t-1) with beta1 negative, exactly the form used here, so no
convention difference can absorb it (unlike b0_m_e above, where one does).

## b0_x

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1705.*

FX-bearing levels pcm_f_level/e_level each carry a single unit root, driven by eps_pcm_f/eps_e_lvl
(orthogonal to eps_i) so the FX level channel is neutral under eps_i.
⚠ CORRECTED 2026-08-11 (PPPANCHOR): e_level is NO LONGER A RANDOM WALK IN ITS OWN SHOCK. It
error-corrects to pQ_level_nm_cyc - pcm_f_level + s_bar at lambda_ppp, so eps_e_lvl DECAYS
(half-life 9.4q) and only pcm_f_level's and s_bar's unit roots survive in it. The old wording
-- 'random walks ... driven only by' -- was true before the anchor and is false after it.
--- Trade quantity coefficients (SA data) ---

## b1_c

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L4839.*

b1_c: RE-EXAMINED 2026-08-09 (XM follow-up 4a) and DELIBERATELY LEFT AT THE CLAMP. The evidence is
genuinely window-dependent, and the pattern is the one the register already ruled NOT adopt-grade for
the policy-rule Du leg (P5 monetary F4): significant only when COVID is DELETED, not when it is present
in any form. Measured on the shipped (retired-b_HtM) live form, HAC:
full 1993Q2-2026Q1      -0.0952  (t -1.48)   <- the clamp's stated justification, still TRUE
to 2024Q4               -0.0896  (t -1.41)
pre-COVID to 2019Q4     +0.0757  (t  0.58)   <- right sign, NOT significant
2020-21 quarters DROPPED +0.1297 (t  2.40)   <- significant, and close to FR-BDF's +0.17
Two of four windows significant-positive, two insignificant, full sample negative. Adopting +0.13 was
probed and costs a further 6.7% deepening of the monetary IRF (yhat_au -0.5536 -> -0.5907 %) on top of
XM-C5 — a material behavioural change bought with a window choice. It would also be a Tier-3 event:
b1_c is mirrored in aux_consumption.mod (h_pac_c) AND aux_consumption_dd.mod (the kappa_c_gn mint), so
it needs regen_hpac + patch_hpac + regen_kappa_c_gn, not a scalar edit. Becomes adoptable if a future
vintage restores significance with COVID retained. Artefact:
research/blocks/households/consumption_followup_2026-08-09/results_x1_consumption_sr.txt

## b_ECM_en

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L5124.*

⚠ t=+1.47, INSIGNIFICANT -- taken VERBATIM anyway, not calibrated up. It is
right-signed, and the doctrine is estimate speeds / impose targets: the
TARGET (omega_en) is what carries the economics here and it is overwhelming.
Calibrating the speed up would have flattered the change.
⚠⚠ THE TWO DIRECT COMMODITY LEGS NOW SHIP AT ZERO, and this is a substantive ruling, not tidying.
They were 0.0346 (food, t=2.51) and 0.0989 (energy, t=1.85) [superseded]. Re-estimated INSIDE the
new specification -- i.e. asking what the broad commodity index adds once the actual fuel-import
price and the domestic VA price are both in the equation -- they come back NEGATIVE:
food -0.0251 (t=-1.88, insignificant), energy -0.0979 (t=-2.89, SIGNIFICANT). The reading is that
the old legs were PROXIES for the missing fuel channel, which now exists explicitly and
structurally (dln_pcom -> p_oil_usd -> beta_fp -> p_fuel_usd -> p_M_e -> the energy target), so a
surviving direct leg double-counts. Zero rather than the negative point estimate because §5.31
finding 3 established by local projection that a NEGATIVE commodity->CPI response is REJECTED by
AU data (+0.0290 %/q per pp, t=+3.70), and adopting -0.0979 would push the total toward the
rejected sign. The parameters are KEPT IN THE EQUATIONS at zero so the direct leg stays
measurable -- ⚠ §5.31 finding 5(i) records that the committed eps_pcom -> pi_au pin was ~100%
these two legs, so that pin MUST be re-measured against the §5.31 local-projection benchmark
rather than assumed. See the register entry for the measured outcome.

## b_ECM_pc

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L4888.*

XM-Q THAT IS NOT AN ESTIMATE, and the reasoning is on the record because the
alternative readings are all defensible:
- 0.0888 (t=+9.55) came from a specification that OMITTED rho_pc, a
regressor with t=+17.02. It is an omitted-variable-biased estimate, not a
robust one, and re-running the SAME estimator with rho_pc present sends it
to +0.0055 (t=+0.84).
- 0.0055 is the correctly-specified point estimate but it is UNIDENTIFIED
(§5.34(b)'s finding that persistence and pipeline cannot be told apart
applies here too) and it implies a 126-QUARTER half-life. That is a worse
non-anchor than the 86-quarter b_ECM_pih this repo fixed hours earlier for
exactly that reason, and p_C_level is now LIVE in the dwelling-investment
target via a_ih_pnew, so a level that never returns is not acceptable.
- 0.0300 gives a 23-quarter half-life, the same order as every other EC
speed in this block (pib/pih 0.07, px 0.0347, pm_ne 0.0255), and is
bracketed by the two estimates. FR-BDF eq.80's beta_3 = 0.05 is the family
comparator.
⚠⚠ WHAT THIS VALUE DOES NOT DO, stated plainly because the sweep makes it
look otherwise: it does NOT cure the late FX-driven reflation hump. That hump
is present at EVERY setting from 0.0055 to 0.0888 and is a genuine, newly
VISIBLE property of the model -- with realistic CPI persistence the fast
early disinflation no longer dominates the s_gap overshoot-reversal around
Q15-Q19. Above ~0.035 the hump merely becomes larger in absolute value than
the Q5 disinflation trough, which flips the reported peak's SIGN. Choosing a
value on the safe side of that crossover would be gaming a max|.| statistic
if it were the reason for the choice; it is not, and the hump is carried to
the register as an OPEN finding with its own measurement.

## b_ECM_pih

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1872.*

data/pac_blocks/results_houseinv_deflator_ecm.txt (b_ECM_pih=+0.0080, t=+1.38).
XM-P2: was 0.0080 (t=+1.38, insignificant) — a half-life of 86 QUARTERS, i.e. the
dwelling-investment deflator error-corrected to its target on a 22-year clock and
was a near-random-walk relative to it. That was tolerable while p_IH_level fed only
reports, which is the reason the estimator's own verdict line gives for taking it
verbatim; XM-H2 falsified the reason yesterday. CALIBRATED-DISCLOSED at 0.07 = its
own sibling b_ECM_pib (wp1044) and ~ FR-BDF's 0.09 (Table 4.7.6 beta_4).

## bad

*parameter. Lifted 2026-08-12 from `dynare/gates/check_gn_residuals.m` pre-lift L227.*

⚠ NaN MUST NOT READ AS PASS. max() drops NaN silently, so before 2026-08-09 a block whose
coefficients failed to parse produced "Housing Investment sum = NaN (dev NaN)" one line above
"PASS: max deviation from 1.0 = 1.11e-16" -- and that is exactly what this gate printed for a
full day after the b0_ih parse broke. The parser is now anchored (see extract_param_value), and
this is the second, independent guard: a non-finite anywhere is a hard failure, not a skipped row.

## beta1_tp

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1479.*

XM-F1 (2026-08-10): beta1_tp 1.0 -> 0.0. This DISCHARGES the rider left by its own adopting
commit b1a06ae2 (2026-06-16): "RE-VERIFY beta1_tp resonance after W1". W1 (wacc -> investment)
has since landed, and the parameter had never been estimated at all — its own artefact
(data/pac_blocks/results_term_premium.txt, section "[domestic cyclical D1]") records
beta1_tp = 0.00 as the recommendation, with 1.0 taken "per workplan", sign asserted not
measured. Estimated now for the first time (results_financial_block_xm.txt S4, tp_proxy =
au_i10/4 - au_irate, HAC): EVERY point estimate on a realized gap is NEGATIVE where the model
imposed POSITIVE — gap(-1) -1.508 (t -1.57), gap_t -0.480 (t -0.59), pre-COVID gap(-1) -2.002
(t -1.06), all in model space; the ECB-MC regressor (forward-average gap, its DE_G_YER_E10Y)
gives +0.742 (t +0.34) at 8q and -4.649 (t -0.70) at 20q. Nothing is significant at any
horizon or sample, and the sign is unstable — the channel is UNIDENTIFIED in AU data and the
imposed value was wrong-signed against every lagged/contemporaneous point estimate. Not a
theory target (ECB-MC eq for U2_TP_10Y estimates this loading freely), so the coefficient
policy sends it to zero rather than to a calibration. NOT cosmetic: at rho_tp=0.8807 the old
value carried a long-run 1.0/(1-0.8807) = 8.4, i.e. ~34bp p.a. on the 10Y per 1pp of sustained
output gap. It also DOUBLE-COUNTED chi_i10y_pv=4.00, which already prices the expected labour-
gap path into i_10y (register §1.-21); the surviving cyclical premium is the documented one.

## beta_pc_m_belief

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1264.*

EXACTLY its prior mean of zero, at 9% contraction. THIS IS THE GATE THE F5 FX
BELIEF STATE DIED AT -- b_s_gap's only outlet in the companion is pi_m, and
pi_m's only outlet is this coefficient, so at -0.0003 the whole FX belief
channel was built and multiplied by ~zero (pv_i_uip loaded b_s_gap at -2.1e-04
against b_yhat_nm at +3.54, a ratio of 1:16,700). Now 33% contraction and
correctly signed. Corroborated independently: the date-fixed direct estimator
returns +0.0356 (t=1.47), the same magnitude and sign. Still not significant on
its own, which is why doctrine's "impose the theory target where the local
estimate is unidentified" is what carries it -- and the live model's own ERPT,
(1-rho_pc)*omega_pc = 0.0733, brackets it from above.

### c_hat — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/aux/aux_consumption.mod` pre-lift L224.*

F9 2026-07-04: mining income leg nets the foreign-owned share (1-phi_fo) -- mirrors live c_hat capacity netting

## cache_path

*parameter. Lifted 2026-08-12 from `dynare/gates/check_pac_restrictions.m` pre-lift L137.*

SECOND instance of the 2026-07-27 restructure defect (found 2026-08-01 when the fix above
let this file run again): this resolved to dynare/gates/aux/, so the leg SKIPPED silently
and the guard reported 16/17 instead of 17/17. That is the leg that exists BECAUSE
kappa_c_gn once sat 18.3% stale for three weeks -- it had been inert for five days.
Exposure was bounded: .githooks/pre-commit Checks B and C cover the same desync on the
correct path, so nothing could actually have been committed stale.

## chi_i10y_pv

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1741.*

sustained-equivalent gap (peak ~0.0006 under 100bp eps_i at MCE) => realized premium swing
~0.21pp and i_10y peak -0.17pp per 100bp -- yield-curve inversion of empirical size.
term premium on the EXPECTED labour-gap path (ECB-BASE WP2315 p.37/48: term premia are
functions of EXPECTED output gaps). Reads pv_u_gap -- model-consistent PV at MCE, the
belief-companion literal at REGIME=0 -- so it anticipates the whole gap path under MCE.
commodity-income absorption channel into the MARKET residual gap (sustainable ToT-funded absorption, not a gap).

## chi_i10y_u

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1729.*

margin eater (solo it breaks the m_xres ray at lambda=256; DIAG_ATTRIB.txt) -- the expected-gap
premium chi_i10y_pv carries the damping instead, ray-harmlessly. Do not raise without re-running
the attribution ray.
long-rate unemployment-gap term (PEER-B finblock:131/134: ri1y -0.65*rnu_gap, ri10y -0.55*rnu_gap;
PEER-A F2 rule reads du; ECB-BASE term premia are functions of EXPECTED OUTPUT GAPS, WP2315 p.37/48).
PERCENT class: enters i_10y as -chi_i10y_u*(100*u_gap(-1)) -- visible bridge.

### chi_iad_ih — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2222.*

(was 1.464597448420, a pre-Package-A vintage on a superseded target)

### chi_iad_x — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2226.*

PACKAGE A v3 (2026-08-07, was v2 0.530945 need-basis; v1 0.744662 sat on
PRE-basis-rewrite rows): the x leg moves from the v2 NEED basis (imp +
doorless mn/dw/ag content, weighted 0.172006) to the pure IMPORT basis
imp_x = 0.121274 — the oth-leg's 9.4c/$ of doorless supply content is no
longer charged to imports; it is a disclosed wedge pending a doors ruling.
Farm stays EXACT at imp_xag (the §1.-16 ruled target) via the derived
q_iad_xag below; res/oth share the small within-x residual factor (~0.96,
the energy-twin allocation strain — see q_iad_xnr).

## chi_iad_xag

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2320.*

---- TWO-BASIS iad EXPORT SPLIT (2026-08-07; ADOPTED same day, principal's ruling — register §1.-16) ----
§1.-7 RULING OWED (1) / §1.-13: farm exports were charged imports at the generic non-resource
intensity q_iad_xnr although the I-O like-for-like import content of the xag column is
imp_xag = 0.1416/$ (§1.-13: imports only, NOT leak_xag 0.164 which includes net product
taxes). The two-basis structure mirrors the m_xoth/m_xag three-way idiom at Stage I:
SUPPLY-routed farm exports (dln_x_ag_use — Stages I/N route the ag VA explicitly) are re-based
to the supply-basis content q_iad_xag; generic dln_x movements ride q_iad_xoth. Under
PACKAGE A (register §1.-18) BOTH bases are now IMPORT contents — the old "1 − routed VA"
demand basis on the generic leg is retired with the rest of the need-basis calibration.
Both iad twins carry the same term with their own w_iad_*_x weights (the §1.-6
both-twins-in-one-commit condition is met inside this single edit). Assigned HERE because
q_iad_xag reads mu_iad_x AND mu_iad_e_x (order — an unassigned Dynare parameter is NaN,
not 0). MOVED below beta_m_ne/beta_m_e 2026-08-07 v2: the precision-fixed q_iad_xag divisor
reads them (same NaN trap, caught before compile).

## chi_ivmcap

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2066.*

CAPACITY-margin domestic-absorption leg of iv_m. §1.-8 anatomy: under eps_pcom the mining
response is ALL capacity (q_m_gap ≡ 0), so the utilisation-keyed iv_m catches nothing.
At 1, iv_m also absorbs the DOMESTIC share of the de-drifted capacity level (ln_QN_m_cyc)
with the SAME (w_qn_m − export-routed content) netting as the utilisation leg — the ~19.7%
of mining output sold domestically (feedstock/refining/gas). PEER-A comparator: A15A KSMIN.
At 0 the leg is exactly 0 (bit-identical).

## chi_m_cyc

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1736.*

gross sales; tradeblock:217, IMPOSED there too). 1.00 also passes all gates but halves the
determinacy-ray ceiling (1.18 -> 1.14; DIAG_ATTRIB.txt) -- kept at the family value.
cyclical import leakage beyond I-O content, in the ln_m_ne_eq ECM target (PEER-B tradeblock:217:
SR import elasticity 1.5 on gross sales vs LR 1.0 -- the family's main multiplier drain).

## chi_nfa_i

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1544.*

chi_nfa_i -- NET INTEREST INCOME ON THE FOREIGN POSITION. NEW 2026-08-11. This is the debt-dynamics
feedback every comparator has and AUSPAC did not: PEER-A D19/D21 (ydpoz = vdpoaz(-1)*ri90/400 +
vdpofz(-1)*wrigl/400), PEER-B netlendingblock (YDEZ_xy = VDEZ_xy(-1)*rde_xy), ECB-MC eq.64-65 (foreign
assets earn R_US10Y, foreign liabilities pay the DOMESTIC long rate). Before this, inc_out_gap was a
mining-dividend leg alone, so a larger net foreign debt cost the current account nothing.
ESTIMATED on ABS 5302 T16 net interest income vs net foreign debt x the 10y yield:
NII/Y = 0.500 * (i10 * NFD/Y),  HAC(8) se 0.067, t 7.43, R2 0.704, n=133 (1993Q1-2026Q1);
ex-COVID 0.483 (t 6.57), 2nd half 0.506 (t 5.84), 1st half 0.299 (t 2.01) -- same sign throughout.
The 0.50 (not 1.0) is the NET concept: gross foreign assets earn interest back, and much of the debt
is short-dated or hedged. Applied to the WHOLE nfa_gdp rather than a debt slice because Australia's
NIIP is 94% net debt (-47.0% of annual GDP vs -49.8% total) and, as PEER-A D37 makes explicit, the
marginal financing instrument IS debt. ⚠ The residual ~6% equity slice is double-counted against the
phi_fo mining-dividend leg; that is inside the estimate's own noise.
⚠ SCOPE: the STOCK leg only. The companion RATE leg (d income / d i10 = chi * nfa_level_ss, with the
measured nfa_level_ss = -188.16 in quarterly-GDP class) was DELIBERATELY NOT IMPLEMENTED. It would
route i_10y into nfa_gdp -> alpha_s_nfa -> s_gap, and at the committed alpha_s_nfa/theta_nfa it makes
a 100bp rate rise DEPRECIATE the AUD by ~4.2% -- wrong-signed for monetary transmission, and large
only because of the 1/theta_nfa = 20 amplification that section 4 below shows has no empirical
support. Re-open it only together with M7. research/blocks/trade_fx/bop_netlending_2026-08-11/.

## chi_rpk

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2000.*

XM-B3b (2026-08-09) — relative-price LEVEL leg of uc_k. ADOPTED at chi_rpk=1 by the principal's
ruling the same day ("it seems like a good idea to include"); it shipped at 0 for one day while
the ruling was outstanding.
All four references carry it (FR-BDF eq.65 multiplies the whole bracket by P_IB/P_Q; ECB-MC's
code by DE_Y_ITD(-1)=ITD/YED; PEER-B divides cash flow by pibpt*kt(-1); PEER-A carries
rkdman*piman/pkman in the q denominator), and it is the missing AU channel: 1-omega_pib = 32.2%
of AU business capital goods are IMPORTED (:1415), so WITHOUT it a PERMANENT real depreciation
reached desired capital only as a decaying cg_k blip. The loading is derived, not calibrated
(UC = RP*X, RP_ss=1 => d UC = uc_k_ss*rp_k/100), and it works exactly as derived (probe
diagnostics/xmB_totperm_probe.m: eps_tot_perm x10 => rp_k -0.254% => uc_k -0.0079 %/q =>
rKB_hat -0.00315 = the log-user-cost move EXACTLY => k +0.26% = -theta_kq*rKB).
THE ONE COST, MEASURED AND DISCLOSED: it gives a PERMANENT ToT shock a PERMANENT hold on the
capital stock, so aggregate potential moves permanently while demand-side GDP does not fully
follow it (imported machines raise capacity without raising GDP, and theta_dem=0 leaves no
reconciliation EC). check_bk_var's eps_tot_perm REVERSION leg goes 0.025/0.277 = 9.1% of peak ->
0.029/0.273 = 10.5%, past its 10% threshold — see the NM_REV_EXEMPT adjudication in
gates/check_bk_var.m, which exempts the reversion leg for eps_tot_perm ONLY (the only PERMANENT
shock in the non-monetary set) while keeping its MAGNITUDE leg binding. The probe traces the
residual to Q6000: it SETTLES (max|eig(T)|=1.0, flat from Q400), it does not diverge — it is the
demand-vs-VA wedge of register §1.-20, which is CLOSED. The wedge is pre-existing (9.1% on the
incumbent, i.e. the gate was already one tenth of a point from firing); this leg enlarges it 14%.

## chi_xdd

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2073; `dynare/au_pac.mod` pre-lift L2080.*

PEER-B-RESIDUAL EXPORT CROWD-OUT (2026-08-07, ADOPTED same day — research/peerb_residual_exports_2026-08-07/):
short-run displacement of resource-export shipments by domestic absorption of mining content, the demand-side
mirror of the Stage O/O-CAP supply-side inventory disposal. chi_xdd = the crowd-out share of the mining-VA
hard residual (1 = PEER-B's x = y − e in content terms; ABS gate test: right-signed, unidentified between 0 and
the hard bound −0.245 — results_xres_crowdout.txt). LR untouched: ln_x_eq stays capacity-anchored, the b0_x EC
pulls the level back (SR displacement, LR capacity — the ruled hypothesis). At 0: every term multiplied by 0.

less of a concern than having an internally consistent model" — the full closure is
the internally consistent form: demand-side disposal one-for-one in mining-VA terms,
the exact mirror of the O-CAP supply side, so the x=y−e identity is closed at I-O
strength on BOTH margins). The ABS gate measured the crowd-out right-signed but
unidentified between 0 and this bound (results_xres_crowdout.txt) — chi=1 is a
CALIBRATED-DISCLOSED theory point, not an estimate. Census: non-EC residual −17.1%,
monotone on [0,1], IRFs intact (CENSUS_XDD.txt; register §1.-19).

## chi_xddx

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2092.*

W1 (wedge endgame, register §1.-20): the xoth-EMBEDDED absorption channel — mining content of
NON-RESOURCE exports (processed goods: metals, LNG-processed, manufactures) drawn from the same
fixed mining pool as raw shipments, displacing x_res through the SAME chi_xdd machinery (no new
mechanism; one more term in xdd_absm). W1 gate (results_xoth_substitution.txt): bo = −0.0901
(t=−1.75), point estimate ON the I-O hard bound −0.070 — the data weakly PREFERS full
displacement over zero. The ag (0.0324/$) and dwellings (0.0208/$) content of xoth stays
DOORLESS-DISCLOSED: the ag displacement is a tested negative (AG_TWIN_NEGATIVE.md) and
dwellings is §5.44-closed — both are part of the documented floor (W3).

## chi_xsup

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2148.*

bit-identically (it zeroes the dln_x push AND collapses dln_x_res_use to
dln_x_res_cap, the previous correction driver, exactly). VERIFIED 2026-08-04:
with chi_xsup=0 and q_iad_xnr=1, check_bk_var's report is byte-identical.

## dln_c

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2968.*

STAGE H (2026-08-04, rationale at chi_csup): + the rent leg. Rent consumption is dwellings
output by construction, so total consumption = the PAC object + s_crent*(rent volume gap).

## dln_m_ne

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L3784.*

XM-T1 TESTED NEGATIVE 2026-08-10 — DO NOT RE-CHASE. The coefficient on `iad` here is
imposed at exactly 1.0, where all three comparators are supra-unitary on the CHANGE in
import-adjusted demand while keeping the long run at 1: ECB-MC eq.17 alpha_2mtr = 1.496
(se 0.205, and 1.496-1.498 in the other four countries), PEER-B tradeblock:84/217 1.5
imposed with a (1-1.5)*trend correction, FR-BDF eq.75 beta0 = 1.91 (se 0.13) on lagged
Delta d_MO. NB the chi_m_cyc comment at :3253 cites "PEER-B tradeblock:217" for a LEVEL term
in the target; tradeblock:217 is in fact this short-run coefficient, so the citation names
the wrong equation position. Freed on AU data `iad` estimates 1.3694 (HAC se 0.1228),
which REJECTS 1.0 at t = +3.01 and does not reject 1.5 — but that is a COVID artefact and
nothing else: pre-COVID (<= 2019Q4) it is 0.8360 (HAC se 0.1658), which does NOT reject
1.0 (t = -0.99) and REJECTS 1.5 at t = -4.01. Robust to dropping the EC gap (1.3466) and
to the gap definition (1.2816). The unit coefficient is the Australian answer; the
family's short-run overshoot is not. Same COVID-fragility pattern as the policy-rule
speed limit (register, monetary F4). In the same run the chi_m_cyc LEVEL object tests
insignificant (+0.0913, t = +0.43) and does not displace `iad`, so chi_m_cyc = 0.50
remains what §1.-21 already ruled it: a calibration no AU estimate overrides.
Artefact: data/pac_blocks/results_trade_relprice_xm.txt, Q2 blocks S1-S5.

### e_level — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L3256.*

SS differential lives in de_level's drift; cyclical adjustment in the real s_gap (a quarterly-PPP leg here was rejected).
★★ R-B (2026-08-11): the -lambda_ppp leg is the ECB-BASE eq.38 FX-side LEVEL anchor. See the
lambda_ppp parameter block for the measurement, the caveats and why this leg and not theta_rer.
The EC object (pcm_aud_level - pQ_level_nm_cyc - s_bar) is the REAL rate net of its commodity
equilibrium: SS-neutral (all three are SS=0, :4547/:4367/s_bar via pcom_bar SS=0), and ENTIRELY
LAGGED, so no contemporaneous term enters the exchange-rate jumper loop -- the same discipline
that the i_10y/i_10y_eh split was built to enforce (a contemporaneous premium in the UIP reader
once consumed 91% of the determinacy-ray margin, DIAG_LAGPV 2026-08-08).
It must sit HERE and not on s_gap: s_gap is stationary by construction and routing this level
relation into it would violate the standing never-route-I(1)-into-a-gap ruling.

## eq_piQbel

*equation. Lifted 2026-08-12 from `dynare/aux/aux_pQ_nm_dd.mod` pre-lift L78.*

VA-price belief error-correction (cointegrates with pq_star). Separate
additive lagged levels (pilot gotcha #4: NOT factored a_bel*(star-bel)).
EC speed a_bel = (1-rho_pQ_aux); the live a_pQ_w wage loading is carried as
the belief's own forcing (here folded into the EC so the companion is the
cointegrated {piQ_bel, pq_star} pair).

## fl

*parameter. Lifted 2026-08-12 from `dynare/gates/check_nl.m` pre-lift L245.*

============================================================================================
W1.M6 -- floor measurement (measured, not assumed): unit roots integrate Newton error without
decay, so the negligibility threshold NOISE must be validated against a measured floor.
eps_pcom is the largest measured payload (established prior runs) -- re-run it at tol=1e-14.
============================================================================================

## check_gn_residuals.m — retired paper-comparison block

*block. Lifted 2026-08-12 from `dynare/gates/check_gn_residuals.m` pre-lift L247.*

% Paper comparison
REMOVED 2026-07-25 (NEXT_STEPS 1.1). This block printed a hardcoded "paper Table 16.2"
row set that (a) three of five rows failed the b0+AR+omega+GN=1 identity, and (b) no
tool in the repository reproduces on ANY convention -- so it could not serve as a
comparison baseline. C22's adversarial review called for its removal; the removal landed
in a since-deleted root copy of this script but not here. The RDP tables
(tab_F_growth_neutral.tex, and the tab:gn duplicate in S11_properties.tex) have been
rebuilt on the live convention this script computes, so the diagnostic and the paper are
now on one convention and the comparison block is redundant as well as wrong.

## repin_irf.m:L306

*block. Lifted 2026-08-12 from `dynare/pins/repin_irf.m` pre-lift L306.*

---- helpers (M6 pin-coverage additions, 2026-07-26) ----
Sign guard on the commodity->FX impact response. This is a PIN-FILE-VISIBLE assertion, not a
hard error: repin_irf is the single source for the pin file and must always produce a complete
file, so a wrong sign is reported loudly in-band rather than aborting the run. Same philosophy
as the derive_*_pins self-asserts, one level softer because those verify arithmetic against an
existing artefact whereas this one characterises the model.
SIGN CONVENTION -- read this before editing the test, it is counter-intuitive and I got it wrong
once: s_gap UP = DEPRECIATION (au_pac.mod:1436 "model sign s up=DEPRECIATION"), and the
commodity term enters s_gap with a MINUS precisely because "AUD appreciates with world commodity
prices" (au_pac.mod:1404). So a commodity boom must drive s_gap NEGATIVE, and the correct
impact elasticity is NEGATIVE in every regime. The committed REGIME=0 peak of -4.211% and
beta_s_tot's own ratified sweep target (~-5%) are both negative for the same reason.
NB the M6 deliverables quote these elasticities with the sign flipped (appreciation-positive),
so M6's "+0.0188" and this file's "-0.018837" are the SAME response, not a discrepancy.
MONETARY sign guard (2026-08-11). Owed since the VAR-expectations re-read (register 1.-33 §9):
the pin file carried a [SIGN OK] assertion for the COMMODITY shock and NONE for the monetary
one, "which is exactly why this survived" -- a 100bp tightening DEPRECIATING the AUD sat in the
published pin file across several re-pin cycles. Unlike the commodity guard this one cannot test
impact (the backward regime has no jump: REGIME=0 s_gap starts at +0.004%% and the appreciation
builds to Q7), so it tests the TRANSMISSION HORIZON, matching fx_ok in check_bk_var.m/check_bk.m.

### g_lambdaN — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1299.*

XM-P6 (2026-08-09): omega_pQ = 0.46 DELETED — declared, assigned, and referenced in no equation.
It was FR-BDF's omega from the value-added-price short-run equation (wp736 Table 4.4.3), where it is
the sum of the PAC expectation weights and appears only inside that equation's trend-anchor
coefficient (1 - beta_1 - omega). AUSPAC cannot carry it: its PAC target piQ_hat is a STATIONARY GAP
(SS=0), so the anchor is imposed by writing pQ_level_nm in de-drifted form and adding pi_ss_au, and
the actual omega is the h_pac_pQ_nm_var_* SUM — which is exactly what gates/check_gn_residuals.m
computes, and its :35 comment has called omega_pQ dead since it was written. Left in place it
generated FALSE PUBLISHED PROSE in two different directions (paper_sections/24-appendix-E lists it
among live "deflator import / VA weights"; rdp/_inventory/mod_chunk_02 calls it "import weight in GDP
deflator"; it is neither). SAME-CAUSE SURVIVORS, NOT deleted here because they are outside this
pass's block: omega_c=0.369, omega_ib=0.35, omega_ih=0.3 — the identical imported PAC omega, equally
dead, equally named in check_gn_residuals.m:35.

### gamma_m_pne — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2286; `dynare/au_pac.mod` pre-lift L2290.*

gamma_m_ne DELETED 2026-08-11 (XM-T2, W6): it multiplied the RER gap, which the target no longer
reads. DELETED rather than set to zero -- the uc_h_gap lesson: a live channel multiplied by zero is
invisible to every guard in the battery, and Check J exists because that happened three times.

ECB-MC eq.16 AS SPECIFIED, with the alpha_2^mtr trend -- without the trend the coefficient
is a trend-on-trend artefact of the 1990-2020 fall in AU import prices. HAC t -14.9 full
sample, -0.7937 (t -10.7) pre-COVID, inside the family's [-0.30, -1.11] (ECB-MC eq.16
-0.30 se 0.024 across all five countries; FR-BDF eq.74 +1.11 opposite convention).
The cyclical response is near-preserved: LR pass-through (1-beta0_pm) = 0.56 x -0.8615
= -0.48 per pp of RER against the retired leg's -0.40.
data/pac_blocks/results_trade_relprice_xm.txt Q1.

## gamma_oil_belief

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1275.*

The data say ~zero at every sample cut (free OLS -0.0052, t=-0.41) and the LIVE
gamma_oil is 0, so the old 0.0239 was the outlier, not the estimate.
NB it is still != live gamma_oil (0), so check_belief_sync's Tier-1a
"sanity that the suffix matters" leg continues to pass. That leg would have to
be retired if this is ever taken to exactly 0.

## gamma_x

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1761.*

XM-T3 (W6, 2026-08-11): re-argued object AND re-valued. The old 0.4 was a CALIBRATED elasticity on
the RER gap, disclosed as unidentifiable on AU data -- and it was unidentifiable BECAUSE the object
was wrong: on its own object the estimate is +0.584 (t +1.31) full / +0.562 (t +1.28) pre-COVID,
insignificant in both, EG-ADF -1.50/-1.40 with residual AR(1) 0.976, i.e. a spurious regression; and
conditional on competitiveness it is -0.167 (t -0.73), WRONG-SIGNED. On price COMPETITIVENESS, which
is what every comparator reads, the same data gives +0.3928 (HAC t +13.5) full and +0.3833 (t +11.2)
pre-COVID -- stable across COVID and essentially the incumbent magnitude. So the VALUE barely moves;
what changes is that it is now ESTIMATED on an identified object instead of calibrated on a dead one.
Family: ECB-MC eq.19 -1.03..-1.16, FR-BDF eq.70 -1.27 (opposite sign convention, relative price).
data/pac_blocks/results_trade_relprice_xm.txt Q3.

## gates_dir

*parameter. Lifted 2026-08-12 from `dynare/gates/check_identities.m` pre-lift L19.*

REPORT CAPTURE (added 2026-08-03, main session): this gate emitted its verdicts to the CONSOLE
ONLY -- it wrote no artifact at all, so its evidence (now including identity (6) and the sd_gap
control block that the sd_gap investigation relies on) survived only in a terminal scrollback.
Every other battery member leaves a report. The gate uses ~19 direct fprintf calls rather than
an L{} accumulator, so `diary` captures them verbatim with no restructuring and no behaviour
change. Delete-first because diary APPENDS (a stale run must not accrete onto a fresh one).
Started AFTER the dynare call on purpose: the preprocessor resets diary state (verified -- an
earlier placement above the call captured one line then went silent), and this also keeps the
compile chatter out of the artifact.

## h_pac_c_var_s_gap_lag_1

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1180.*

F5 h-vector slots for the new s_gap companion state (2026-07-04 close-out; values written by patch_hpac after regen):

## h_pac_c_var_wt_H_real_gap_lag_1

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1017.*

⚠ COMMENT CORRECTED 2026-08-11. This used to read "c_hat doesn't load on wt_H_real_gap (=0);
b_HtM enters ln_c_level directly" [superseded]. Both halves are now false as written. The LIVE
c_hat DOES load on wt_H_real_gap, and heavily: the P1/F3 recomposition (2026-08-08) added
beta_cl*(wt_H_real_gap(-1) - yh_inc_agg(-1)) at beta_cl = 0.5135. And b_HtM was RETIRED to 0 on
2026-08-09 (04886fea), so it enters ln_c_level at zero.
The zero below is nevertheless CORRECT, for the reason recorded at the c_hat equation: the
recomposition tilts are netted against yh_inc_agg, which is HOST-ONLY and not a belief-companion
state, so the tilts are a DOCUMENTED SEAM and deliberately absent from the companion's var_c row.
The h-vector loading is therefore zero by construction, not by neglect.
⚠ DISCLOSED, because the seam is not small: the agents' forecast of c_hat omits a live channel
carrying beta_cl = 0.5135. That is a design decision of the P1/F3 package, not a defect, but it
is larger than "seam" usually implies and should be quoted at its size if it is ever revisited.
This is the resolution of the wt_H_real_gap OPEN verdict in dynare/aux/zero_loaded_verdicts.txt.

## h_pac_ib_nm_constant

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1087.*

T3 (2026-07-04 industry-PAC audit): h_pac_ib_nm_* are DEAD in every regime -- the live REGIME=0/2 ib_nm
expectation is the ANALYTICAL kappa form (kappa_pac_ib, growth-neutral), REGIME=1 the MCE recursion.
Kept declared and regen-patched only as the belief-vintage record.

### i_gap — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2905.*

Taylor rule: alpha_i<1 (AU estimate); nominal anchoring carried by pibar_au (SEMI-endogenous: omega_pibar=0.30 de-anchoring weight, reverts to pi_ss at 0.93 -- comment fixed 2026-07-03).

## i_lh

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L4013.*

XM-F3 TESTED, NOT ADOPTED 2026-08-10 — ECB-MC eq(49) cyclical spread on the mortgage leg.
ECB-MC models ALL SIX of its lending spreads as RPR_t = a + rho*RPR(-1) + beta*(1/m)*sum
E_t yhat_{t+i} (wp3119 eq.49; App E FINANCIAL-NFA gives the six: DE_HH_SL_CON / SL_IHN /
SLRN / SCB / SCOE / SL_DEP, each loading DE_G_YER_E10Y). AUSPAC makes only the two NFC
spreads cyclical (and via leverage, not the expected gap); the mortgage margin here, the
deposit margin (spread_dep) and the equity spread (s_COE) are constants or pure ARs. Tested
on AU data (results_financial_block_xm.txt S3/S3b). The effect is RIGHT-SIGNED (negative:
booms narrow the spread) essentially everywhere, and significant in several specs — but
NOT adopt-grade, for two reasons that only appear once you look: (1) the spread level has
rho 0.98-0.997, so every significant forward-average result rests on 3-15 EFFECTIVE
observations once the overlap is counted; (2) the ONE specification with full effective
d.o.f. — differenced, contemporaneous gap — is significant on the POSTED-STANDARD vintage
(-0.0041, t -2.12, n=131) and NOT on the discounted vintage this same commit adopts
(-0.0026, t -1.60, n=86). The significant estimate lives on the series being retired. Same
shape as the XM-T1 lesson: re-run the headline coefficient on the right basis first.
Identifying this properly needs an expected-gap instrument — the SAME instrument the
register already owes for chi_i10y_pv (§1.-21 "STILL OWED"). Do the two together.
Mortgage rate: CASH anchor — omega_lh=1 on the cash rate (variable-rate repricing); the
(1-omega_lh) 10y leg is retained symbolically but is zero (XM-F2, see the parameter block).

### ib_hat — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/aux/aux_business_inv_nm.mod` pre-lift L203.*

ECB-MC D1 (2026-06-05): structural CES user-cost INVESTMENT TARGET (replaces the reduced-form
AR-on-gaps). Long-run attractor = the FR-BDF capital FOC desired-investment level yhat_nm -
sigma_nm*rKB_hat (output minus sigma times the user cost of capital); rKB_hat carries the
policy-rate channel (a_rKB_i*i_gap) + CIT, so the belief now forecasts the user-cost transmission.

### ib_m_hat — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/aux/aux_business_inv_m.mod` pre-lift L175.*

MINING-investment belief target: AR(1) error-correcting to the commodity quasi-rent cash flow
theta_ibm_cf*(1-s_rent_m)*pcom_gap/100. The persistent ln_Leff_cyc anchor (supply trend) is handled by the
structural target's EC in au_pac.mod; the belief forecasts the cyclical commodity component (the realized-vs-
belief seam, cf var_ib in the nm aux).

## id6

*parameter. Lifted 2026-08-12 from `dynare/gates/check_identities.m` pre-lift L80.*

(6) import-deflator composite identity (register close 2026-08-03, research/model_build/accounting_identities/sd_gap_2026-08-03 W2):
p_M_level == w_m_ne*p_M_ne_level + w_m_e*p_M_e_level identically. Marginal guard value is the
recursion FORM premises (single unconditional assignment each; same LT_P group; zero SS) -- the
weight-sum premise is already Check H (i).4. Drift-row style: zero in exact arithmetic; the
residual is a STATIC function of the state (QZ row-error), it does NOT accumulate over H.

## repin_irf.m:L252

*block. Lifted 2026-08-12 from `dynare/pins/repin_irf.m` pre-lift L252.*

-- 10%% commodity eps_pcom, forward regimes (M6 pin-coverage gap closed 2026-07-26) --
Before this, repin_irf emitted eps_pcom lines for REGIME=0 ONLY, so the commodity->FX
response of the two regimes designated for IRF/scenario work was entirely unpinned. That
is the root cause of M6 (no beta_s_tot term in the PVMODE_iuip==1 s_gap branch => the AUD
DEPRECIATED on a commodity boom for two quarters) surviving undetected. Pin the impact
quarters and guard the sign, for the reason given in the REGIME=0 block above.

## check_bk.m:L624

*block. Lifted 2026-08-12 from `dynare/gates/check_bk.m` pre-lift L624.*

CUMULATIVE margin, printed because the per-change drift above is individually tiny and the
comment at EIG_PIN records that "the cumulative figure is what should be compared against the
margin, and nothing does that automatically". Now something does. DET_BOUNDARY is the measured
determinacy limit (ROOT_DISPLACEMENT_RULING.md §4, REGIME=2 only) -- see the PROVENANCE CAVEAT
above: it is one untracked number and has not been independently re-measured.

## check_moments.m:L58

*block. Lifted 2026-08-12 from `dynare/gates/check_moments.m` pre-lift L58.*

Agriculture carve (2026-06-15): the NON-FARM gap is the RBA's clean cyclical signal — it strips the
weather-driven farm sector that yhat_au (post-Phase-2) now correctly carries. Show the volatility it removes.

## imp_xag_io

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2337.*

three-frame split; the §1.-13 target — NOT leak_xag 0.164257).

## kappa_ih_pop

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2419.*

XM-H4 (2026-08-09) TESTED: dln_pop_bar reaches this equation TWICE — here, and inside
ln_Leff_cyc, the ih_hat anchor (unit LR elasticity via a_ih_y). No reference does that,
so it was probed for a double count. VERDICT: it is a pure SPEED device. Under a
permanent +1% population shift, ln_K_dw @Q200 is 0.9652 / 0.9660 / 0.9668 % at
kappa_ih_pop = 0 / 0.5 / 1 — identical to 3 decimal places — while the Q40 transition
moves 0.4211 -> 0.4362. The permanent level stays where it belongs, in ln_Leff_cyc.
(The 0.97 rather than 1.00 at Q200 is horizon, not bias: at delta_h=0.00718/q the stock
half-life is ~96q, so Q200 is barely two of them.) NO double count; leg stands.
Artefact: dynare/diagnostics/xm_housing_probe_report.txt

## kappa_line

*parameter. Lifted 2026-08-12 from `dynare/gates/check_pac_restrictions.m` pre-lift L124.*

---------- 7. kappa_c_gn mint freshness vs current b0_c pin (C5, 2026-07-11) ----------
AUDIT_FINDINGS.md Finding 5 / item iii ("b0+SigmaAR+omega+GN=1 ... any diff is a live bug found
cheaply"). kappa_pac_ib/kappa_pac_ih are LIVE Dynare parameter expressions (recomputed every
build from b0_ib/b0_ih + the aux persistences -- see the kappa_pac_ib/kappa_pac_ih lines below
this block in au_pac.mod) and so cannot drift; nothing to check there. kappa_c_gn is different:
it is a hand-pasted LITERAL minted once (2026-06-20) from a `pac.print` run of the OFFLINE
aux_consumption_dd.mod, and does NOT auto-update when b0_c is re-pinned. This check compares the
live au_pac.mod literal against a CACHED regen (dynare/aux/kappa_c_gn_regen.txt, produced by
dynare/aux/regen_kappa_c_gn.m -- a full Dynare compile, so it is NOT re-run here to keep this
script's "no Dynare run, ~instant" design). If the cache is missing this WARNS (does not FAIL)
and tells you how to generate it, mirroring patch_hpac.m's "missing .inc -- run regen_hpac.m
first" convention.

### kappa_pi_belief — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1209.*

⚠ UNCHANGED, AND THAT IS THE OPEN ITEM. Ruling 2 was adjudicated on
2026-08-10 and the data support 8.52 (SUR) to 13.97 (OLS); the adoption was
BLOCKED by the monetary FX sign constraint, not by the evidence.
⚠ THE "CEILING" WAS RE-DIAGNOSED 2026-08-11 AND IS NOT A CEILING [the earlier
note here said "the sign holds at 7.0 and breaks between 7.0 and 8.0, so the
entire data-supported range lies ABOVE what the model can carry" -- superseded].
The monetary s_gap response is TWO-PHASE in all three regimes (appreciation
trough Q3/Q4/Q7, depreciation hump Q15-Q20), and the old fx_ok tested
max|s_gap| over 200q, i.e. WHICH PHASE IS BIGGER. Hump/trough ratios: MCE
0.137, HYBRID 0.612, VAR 0.969 -- the production regime sits 3% from the flip,
and across the whole range 5.1182 -> 8.5191 each phase moves under 3%. The Q7
appreciation is ~ -0.56% at values the old gate rejected. 56% of the hump is
the -alpha_s_nfa FEER leg, whose REGIME=0-only 1/(1-rho_s)=4.44x level gain
(0.889 vs the forward branch's 0.200) is register M7 / 5.21 / 5.36's open
item; at the forward branch's gain the ratio falls to 0.443 and the
appreciation DEEPENS. So ruling 2 and M7 are the same question.
★ RULED 2026-08-11: RULING 2 IS SEQUENCED BEHIND M7 -- not for want of
evidence (the data support 8.5191) but because at a corrected FEER gain it
clears with 0.557 of margin and needs NO disclosure decision, whereas adopting
now forces one (the published production monetary FX peak would become a Q20
depreciation while the Q7 appreciation stays intact). What blocks adoption is
now the explicit fx_phase_ok ratchet in check_bk_var.m/check_bk.m -- a named
ratchet with a named owner, not an unexplained ceiling.
See research/model_build/expectations_pac/var_expectations_2026-08-10/FX_PHASE_ADJUDICATION.md (register
1.-34); the older NEXT_SESSION_BRIEF.md in that folder is superseded on this
point and carries a header saying so.
THE ADJUDICATION: the belief row's free OLS (+0.1397, t=2.07) and the repo's
direct CPI-Phillips estimate (-0.015, t=-0.27) were assumed to be a genuine
measurement conflict. They are not. Date-aligned onto one key the two sources
are the SAME DATA (inflation gaps corr 1.0000, output gaps 0.9933) and the
ONLY difference is COVID: with the 6 dummies kappa_pi is +0.1397 (t=2.07),
without them -0.0320 (t=-0.62), and the pre-COVID subsample corroborates the
sign independently at +0.0941 with no dummies involved. TWENTY OBSERVATIONS
FLIP THE SIGN OF THE AUSTRALIAN PHILLIPS CURVE -- 2020-21 paired a collapsing
output gap with the inflation surge that followed. ⚠ THE REPO'S STANDING
"AU CPI PHILLIPS IS FLAT" FINDING RESTS ON THE UNCONTROLLED ESTIMATE.
CORRECTED 2026-08-11 at all three live surfaces: the ladder is now SHIPPED by
estimate_cpi_phillips.m (results_cpi_phillips.txt), the RDP S11 claim is
withdrawn in a footnote, and EMPIRICAL_ISSUES Issue 3's evidence line is
replaced. (The earlier note here said the claim also sat in CLAUDE.md; it does
not -- the theta_yed note is in THIS file, at the theta_yed assignment.)
Evidence: research/model_build/expectations_pac/var_expectations_2026-08-10/R2_KAPPA_PI_ADJUDICATION.md.
The value the adjudication would have adopted is 8.5191 -- the SUR posterior
under the same prior-width rule used for the two persistences (a prior may not
be tighter than its own OLS se), landing between the 0.05 prior and the 0.1397
OLS at 31% contraction. estimate_esat_bvar.m ALREADY CARRIES that widened prior,
so re-running it reproduces 8.5191; only the transcription here was held back.

## kappa_w

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1331; `dynare/pins/irf_uncertainty_bands.m` pre-lift L222.*

= kappa_w_effective_tgt / lambda_companion = 34.32 / 0.08225431.
Cause: the ruling-1/3 belief package (beta_pc_m_belief -0.0003 -> 0.0193 giving the FX
belief state a live route into expected inflation, plus gamma_oil/lambda_pi/alpha_pc and
the full h_pac + pv regen) moved the companion again, so lambda_companion went
0.08231571 -> 0.08225431 (rel dev -7.46e-04). SMALL, and deliberately re-pinned anyway:
at 416.9313 the effective wage-Phillips slack slope was 34.294396 against the 34.32
target, i.e. a kappa_w_calib_offset of -0.0746% -- and the 2026-08-10 re-pin's own point
was that it had returned that offset to ~0 for the first time. Accepting a fresh offset
would give it back and let the NEXT companion move compound on top of it, which is exactly
the mis-attribution argument that re-pinned EIG_PIN.R1 at 99% of budget while its gate
was PASSING. Effective slope now 34.320002 (offset +6e-06%). Doctrine as written
(2026-07-25, closed): normalisation constants pin to the belief companion's OWN moments;
the realised live slope is a diagnostic, never a target. Tolerance NOT widened.
[SUPERSEDED: 416.9313, pinned 2026-08-10 against lambda_companion = 0.08231571.]

The 2026-08-10 re-pin's own record, kept because it is the best argument for Leg D:
The belief companion moved when rho_u_gap was re-estimated 0.9123 -> 0.8261, which cut the
stationary slope of pv_u_gap on u_gap by 16.0% (lambda 0.09800361 -> 0.08231571). Leaving the
literal at 351.7 would have dropped the EFFECTIVE wage-Phillips slack slope from 0.3447 to
0.2895 %/q per pp against its 0.3432 calibration target -- a 15.6% weakening of the wage block
that no one chose. Re-pinning holds the effective slope AT the target (gap now 0.00%).
This is the 2026-07-25 companion-space pinning doctrine applied as written: normalisation
constants pin to the belief companion's OWN moments, and the realised live slope is a
diagnostic, never a target. Leg D fired exactly as designed and was adjudicated, not widened.
ALSO RETIRED HERE: the +0.431% legacy Monte-Carlo offset the 351.7 literal carried (it was
pinned 2026-07-04 off an MC lambda of 0.0976 with ~0.7% sampling sd). The new literal is
derived from the EXACT Lyapunov lambda, so kappa_w_calib_offset returns to ~0.
[SUPERSEDED: 351.7, pinned 2026-07-04.]
wage-Phillips slack slope on pv_u_gap. CLASSIFICATION: CALIBRATED-DISCLOSED (was mislabelled

kappa_w: MULTIPLICATIVE perturbation around production value (READ from M_.params, not
hardcoded -- CLAUDE.md no-hardcoded-pins rule; corrected 2026-07-26). An assert below
checks it is still the expected 351.7 (if a future promotion moves kappa_w, this file
must fail loudly, not silently perturb around a stale literal).
rel_se = SE_raw/coef_raw = 0.2003/0.1793 ~ 1.117

## kappa_wG_stab

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2443.*

FR-BDF, needed because cp_gap prices the stock and no family model closes both loops).
0.25 makes the rule's effective per-quarter stock response rho_stab_1*kappa = 0.025/q,
matching the speed of the old rho_wealth_smooth pull-back (0.02/q) that previously
absorbed permanent resource surpluses OFF-model — same absorption, now through a visible
instrument response. At 0.05 a permanent ToT windfall leaves a permanent premium discount
(cp_gap on the quasi-permanent stock) and yhat_au/s_gap fail nonmon reversion (measured
end/peak 11.7%/25%). CALIBRATED-DISCLOSED (P2 2026-08-08)

## kappa_w_rel_se

*parameter. Lifted 2026-08-12 from `dynare/pins/irf_uncertainty_bands.m` pre-lift L230.*

kappa_w RELATIVE SE -- RE-SOURCED 2026-07-28 to the current vintage. The old literal was
0.2003/0.1793 = 1.1171 from the 03-Jul-2026 results_hac_tstats.txt, which predated the
dln_prod fix (4caf8da). The same block re-run post-fix (N=126, k=3, NW lags 4) gives
coef 0.1472, se(cl) 0.2363. Classical SEs are used here (not NW 0.2714) to stay consistent
with the other eight parameters in this fan, which all draw on classical SEs.

## kappa_xq

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1720.*

shift (eps_wdr) leaves ZERO LR gap at theta_dem=0 (DIAG_DIALS PANEL A: end/peak 0.003) --
export capacity absorbs the permanent X-leg content the drain used to bleed off. Applied
through the GRADUAL ln_wdr_cap state (chi_wdrcap=1) so capacity builds instead of jumping.
--- theta=0 closure candidates (2026-08-08, switch-gated, defaults = OFF = bitwise-identical model) ---

## kw_draw

*parameter. Lifted 2026-08-12 from `dynare/pins/irf_uncertainty_bands.m` pre-lift L324.*

SUPERSEDED truncated-normal scheme, retained only for reproducing the old band.

## kw_scheme

*parameter. Lifted 2026-08-12 from `dynare/pins/irf_uncertainty_bands.m` pre-lift L237.*

DRAW SCHEME -- 'lognormal' (default, 2026-07-28) or 'truncnormal' (the superseded scheme).
The old scheme was kappa_w_prod * max(0, 1 + rel_se*randn()). With rel_se > 1 that truncates
a large share of draws to EXACTLY ZERO -- the wage channel switched fully off -- so the
"band" was a mixture of a spike at zero and a right-skewed lobe, not a credible interval:
rel_se 1.1171 -> 18.5% of draws at zero      rel_se 1.6053 -> 26.7%
Re-sourcing rel_se made that WORSE, which is why the constant could not simply be swapped.
The lognormal is positive by construction, so no draw switches the channel off, and it is
MEDIAN-CENTRED on the deployed calibration (mu = log(kappa_w_prod)) with coefficient of
variation equal to rel_se: sigma = sqrt(log(1 + rel_se^2)). The fan is then symmetric in
log space around the value the model actually uses, which is the natural statement for a
strictly positive slope.
Set AUSPAC_C18_KWSCHEME=truncnormal to reproduce the superseded band.

## lambda_i

*parameter. Lifted 2026-08-12 from `dynare/aux/aux_business_inv_nm.mod` pre-lift L57; `dynare/aux/aux_consumption.mod` pre-lift L52; `dynare/aux/aux_employment_nm.mod` pre-lift L51; `dynare/aux/aux_housing_inv.mod` pre-lift L48; `dynare/aux/aux_pQ_nm.mod` pre-lift L69.*

The frozen h_pac vectors are generated UNDER THIS VALUE (verified 2026-06-10: 0.9576 does NOT reproduce them).

The frozen h_pac vectors are generated UNDER THIS VALUE (verified 2026-06-10: 0.9576 does NOT reproduce them).

The frozen h_pac vectors are generated UNDER THIS VALUE (verified 2026-06-10: 0.9576 does NOT reproduce them).

The frozen h_pac vectors are generated UNDER THIS VALUE (verified 2026-06-10: 0.9576 does NOT reproduce them).

The frozen h_pac vectors are generated UNDER THIS VALUE (verified 2026-06-10: 0.9576 does NOT reproduce them).

## lambda_pi_belief

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1196.*

b_pi_au_gap belief-Phillips literals: the FROZEN companion vintage the h-vectors were generated under.
Must equal that vintage's coefficients, NOT the live CPI-block params. gamma_oil_belief != live gamma_oil.
⚠ PROVENANCE CORRECTED 2026-08-10 (VAR-expectations re-read). The whole b_pi_au_gap row is
PRIOR-DOMINATED: at the production shrinkage lambda=0.2 the operative prior sd is tighter than each
coefficient's own OLS standard error, so the data moved the posterior precision by 1-9% and the
"ESAT-BVAR posterior" IS the prior mean. These are CALIBRATIONS and must be cited as such -- their
post sds are not evidence of precision. Measured contraction and the flat-prior estimate the data
actually delivers are in data/pac_blocks/results_esat_bvar.matport.txt (regenerated 2026-08-10 on
the REPAIRED L2 layer; the re-fit that discharge item confirmed NO parameter change is indicated).

## lambda_ppp

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1623.*

★★ R-B (2026-08-11): THE FX-SIDE LEVEL ANCHOR. Register 1.-32's RULING OWED, answered.

WHAT WAS MISSING. ECB-BASE WP2315 eq.38 pins the nominal rate to relative prices in LEVELS with
beta1 = 1, beta2 = -1 IMPOSED (Table D.11, st. error 0.000 -- imposed, not estimated). AUSPAC had
no such restriction on the FX side and delegated the whole job to the price side, theta_rer =
0.0067 (half-life 103 q = 26 yr). Consequence, measured on the pinned probe
(dynare/diagnostics/xmT_fxswitch_probe.txt, eps_e_lvl x10): pcm_aud_level ends +10.00 pp and
pQ_level_nm +0.21 pp -- 2% long-run pass-through, i.e. a permanent NOMINAL shock left an almost
entirely permanent REAL depreciation. That is what blocked the XM-T2/T3 trade patch: the trade
targets read a stationary RER gap, which was the only thing insulating the model from its own
permanent real exchange rate.

WHY THE FX SIDE AND NOT theta_rer -- MEASURED, and this REVERSED the prior of the ticket. The
correction was decomposed on AU data (research/blocks/trade_fx/rer_anchor_2026-08-11/R1_rer_reversion.py; the
object is the model's own pcm_aud_level - pQ_level_nm, built as lnP_US - lnTWI - lnP_AU; ABS 5206
GDP IPD A2303730T, RBA F11 TWI spliced, RBA I2 GRCPAIUSD; 1993Q1-2026Q1, T=133). Regressing each
component of dz on ec(-1) over a COMMON regressor set, so the split closes as an IDENTITY
(residual 1.0e-17 / 1.5e-16, not an approximation):
ec = z - mean          : prices +0.0025 (t 0.42) · FX -0.0292 (t -1.20) · total -0.0305, HL 22.4 q
ec = z - commodity LR  : prices +0.0248 (t 2.29) · FX -0.0709 (t -1.90) · total -0.0765, HL  8.7 q
The exchange rate does 89% (clean row) / 62% (commodity row) of the reversion. theta_rer is real
but small and CANNOT carry the anchor: to deliver the measured TOTAL from the price side alone it
would need 0.077, 11x its incumbent value.

VALUE. 0.0709 is the estimate matching THIS term's object -- the EC below is the deviation from the
COMMODITY equilibrium (it nets out s_bar), so the commodity-conditioned row is the like-for-like
one. Bracketed by the two rows, [0.029, 0.071].

★★ VALUE REVISED 2026-08-11 (W4c): 0.0709 -> 0.0937, AND THE ORIGINAL CAVEAT POINTED THE WRONG WAY.
The landing note called 0.0709 "the UPPER end of the defensible range and the first thing to sweep
if a gate binds". Re-measured on BIS effective exchange rates -- which carry CORRECT TIME-VARYING
TRADE WEIGHTS and need no constructed foreign price (z = -ln REER, FX leg = -ln NEER, price leg =
ln NEER - ln REER, summing exactly) -- it is the LOW end:
US-proxy panel  T=133 : -0.0709 (t -1.90)
BIS narrow      T=175 : -0.1072 (t -3.08)     1964+, the long sample
BIS broad       T=129 : -0.0801 (t -2.06)     1994+, modern weights incl. China
The two BIS panels bracket [0.0801, 0.1072] and are CONVENTIONALLY SIGNIFICANT, which nothing on
the old panel was. 0.0937 is their mean. A second derivation agrees: matching the measured TOTAL
reversion (-0.1105 narrow / -0.1018 broad, mean -0.1062) net of theta_rer = 0.0067 gives 0.0995,
inside the same band. Shipped value implies a 7.0 q shock half-life (was 9.4 q).
⚠ MANDATORY SENSITIVITY BAND [0.0801, 0.1072] on any future re-argument -- never print 0.0937
as a point estimate. The old panel's 0.0709 is now understood as a US-price-proxy artefact:
its commodity-conditioned placebo LEAKED (foreign prices loaded +0.0192, t 1.78) because US
inflation is commodity-driven, which a trade-weighted basket dilutes.
⚠ THE UNIT-ROOT CAVEAT IS NOW WEAKER BUT NOT GONE. On BIS narrow the commodity-conditioned
EG-ADF is -3.113, which REJECTS AT 10% (T=175) -- the first rejection anywhere in this work.
Unconditionally it still cannot reject (ADF -1.837, rho 0.9730, half-life 25.4 q, inside
Rogoff's 12-20 q band). So the anchor is still IMPOSED on theory with the speed estimated --
the coefficient policy, and exactly what ECB-BASE does (Table D.11, st. error 0.000) -- but it
now has some direct empirical support rather than resting on theory plus family precedent.
Evidence: research/blocks/trade_fx/rer_anchor_2026-08-11/{W3_RESULTS.md,R2_rer_bis.py}.

DO NOT ALSO RAISE theta_rer. The measured TOTAL reversion is 0.1062 (BIS mean); this term (0.0937)
plus the incumbent theta_rer (0.0067) gives 0.1004, which reproduces it. Raising theta_rer as well
would double-count the same measured object -- the two legs are jointly estimated in the one
decomposition above, and the BIS panels put the price side at only 3-21% of the correction.

⚠ eps_e_lvl (RENAMED from eps_e_lvl, 2026-08-11) IS NO LONGER PERMANENT: with this leg it decays
at (1 - lambda_ppp), half-life 9.4 q. That is the intended content of the ruling -- a permanent
NOMINAL shock must not leave a permanent REAL depreciation -- and it matches ECB-BASE, whose eq.38
residual q_bar is an AR process. The rename was deferred out of the landing commit so it would not
hide a substantive change, and is now done. WHY IT MATTERED: `_perm` is a live convention -- the
other holder, eps_tot_perm, drives pcom_bar, a pure RW with NO anchor, so it is still genuinely
permanent. Two shocks sharing the suffix with only one of them permanent misleads silently.
⚠ HISTORICAL DOCS DELIBERATELY NOT RENAMED: ~20 files under documentation/_provenance/ and
documentation/paper_sections/ still say the OLD name. They are records of the pre-anchor model and
were correct when written; Check G's doctrine is that history is never rewritten. Grep both names.
e_level REMAINS I(1) -- the LT_RW declaration (:2464) is still correct. The stationary combination
is (pcm_f_level + e_level - pQ_level_nm_cyc - s_bar); pcm_f_level and s_bar are both I(1), so
e_level inherits their unit roots and only the REAL rate is tied down. Same property as ECB-BASE.

## lambda_q

*parameter. Lifted 2026-08-12 from `dynare/aux/aux_pQ_nm.mod` pre-lift L61.*

-----------------------------------------------------------------------
Calibration — synced to production au_pac.mod (post-L2 OLS + Phase L2.A).
E-SAT structural calibrations that survived L2 OLS (lambda_q, sigma_q,
lambda_i, alpha_i, beta_i, lambda_q_us, lambda_pi_us, kappa_pi_us,
trend persistences, i_ss, pi_ss_*).
-----------------------------------------------------------------------

## linirf_ok

*parameter. Lifted 2026-08-12 from `dynare/gates/check_nl.m` pre-lift L262.*

============================================================================================
W1.M9 -- linear-arm-vs-production cross-check: ties the gate's bespoke backward decision rule
(T,R) to Dynare's own stoch_simul(order=1, irf=200) IRFs for eps_i.
============================================================================================

## ln_QN_m

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L3077.*

LEVEL production function (mining capacity): decreasing-returns reproducible capital (time-to-build smoothed)
+ effective-labour-supply leg ln_Leff_cyc (= cumulative pop+lambdaN; POPULATION-SCALE FIX 2026-06-24, was ln_lambdaN);
rest of the g_qm trend via ln_pot_trend. = int(dln_y_star_m), bit-identical pairing (d/dt ln_Leff_cyc = dln_pop_bar+dln_lambdaN).

## ln_Q_E

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L3938.*

de-drifted GDP-E LEVEL: full-coverage import-netted final demand + the -theta_E EC to ln_Q. (The Stage A cap_rec_E
mirror was DELETED 2026-08-08 with the theta-zero closure: it mirrored the theta_dem drains, which are now 0, so it
had frozen identically at its SS.)

## ln_Q_nmk

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L3120.*

DEMAND-DETERMINED (2026-06-24): realized non-market output = supply norm + the DEMAND-determined gap (yhat_nmk_dem,
in GDP-share units, so /w_qn_nmk to express as the sector log-deviation). w_qn_nmk*ln_Q_nmk = w_qn_nmk*ln_QN_nmk +
yhat_nmk_dem, so the headline ln_Q line is unchanged. yhat_nmk_gap is now the BELIEF proxy only (feeds h_pac/PV).

### ln_x_eq — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L3716.*

★★ XM-T2/T3 RE-DERIVED AND LANDED 2026-08-11 (W6), after the PPPANCHOR anchor unblocked it.
Register 1.-32 built this, estimated it on AU data, found the family bracketing it -- and
WITHDREW it, because check_bk_var's non-monetary reversion leg failed: eps_pcom left a
PERMANENT output gap (end +0.156%). The diagnosis was that the blocker was NOT in the trade
block: AUSPAC's real exchange rate had a near-unit root, so the relative trade prices this
target now reads were permanently moved, where every comparator assumes partial reversion.
The stationary RER gap the target USED to read was the only thing insulating the model from
its own permanent real exchange rate. lambda_ppp removed the permanence at source, so the
insulation is no longer load-bearing and the correct price signal can be read directly.
⚠ chi_xcomp DELIBERATELY NOT INCLUDED. The withdrawn patch bundled a capacity-absorption
mitigation (routing competitiveness into ln_wdr_cap) that removed only ~40% of the permanence
and DAMAGED the pinned eps_tot_perm ratchet (|end|/|peak| 0.19 -> 0.60 against a 0.010
tolerance). It existed only to absorb permanence the anchor now prevents. Do not re-add it.

## m_xoth

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2168.*

STAGE I three-way residual: m_x == w_x_res*m_xres + chi_xag*w_x_ag_val*m_xag + (1-w_x_res-chi_xag*w_x_ag_val)*m_xoth
holds EXACTLY by construction, and at chi_xag=0 it returns m_xoth == m_xnr, so the two-way model
is reproduced bit-identically. Derived, never typed -- Check H (a)/(b) tolerance is 1e-9.

## maxit

*parameter. Lifted 2026-08-12 from `dynare/gates/check_nl.m` pre-lift L382.*

W1.M4: tol is now a required argument (callers pass 1e-12; the M6 floor measurement passes
1e-14); maxit raised 12->25; the reported residual is the POST-update value at the accepted
yt (numerics-N3 off-by-one fix -- the old code reported the PRE-update residual whenever
maxit was exhausted); non-finite Newton iterates abort the shock immediately with
maxres=Inf (caller/M5 turns this into an evidence-preserving per-shock FAIL, never error()).

## maxres

*parameter. Lifted 2026-08-12 from `dynare/gates/check_bk.m` pre-lift L32; `dynare/gates/check_bk_var.m` pre-lift L26.*

--- steady-state residual check (load-bearing here: the demote configs set
options_.steadystate.nocheck=1, so Dynare's own SS verification is OFF for the
HYBRID — this is its replacement; audit H3 2026-06-10). oo_.dr.ys is
the SS actually used. tol 1e-6 (the H1 regen made the pv literals SS-exact). ---

tol 1e-6: the H1 regen (2026-06-10) rewrote the pv_* literals in deviation form,
so the old <=5.8e-4 raw-inflation-level leakage is gone; SS is an exact fixed point.

## mod

*parameter. Lifted 2026-08-12 from `dynare/gates/check_pac_restrictions.m` pre-lift L19.*

2026-07-27 restructure defect, found 2026-08-01: this read fullfile(here,'au_pac.mod'),
which after the move resolved to dynare/gates/au_pac.mod -- a file that does not exist --
so the gate threw on its first line of real work and has not run since. The committed
report was frozen at its last pre-restructure run and printed b0_ih=0.2974 against a live
0.5397. Same class as run_ops_layer.m (register §1.-0.6 item 1); a sweep of every
self-locating script under dynare/ found these two and no others, which closes that
section's open "other scripts may carry the same defect" worry.
au_pac.mod is the PARENT of this folder; self-locating (not bare) so it survives a move.

### mu_iad_c — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2205.*

---- PACKAGE A (2026-08-07, principal's ruling — register §1.-18): EVERY leg's mu on its AU
I-O IMPORT-content basis, one philosophy across legs. Supersedes the wp1044 French literals
(c/ib/g were never AU-re-derived) AND the v2 x-leg NEED basis (imp + doorless supply content,
§1.-17) — the ruling keeps the aggregate import elasticity at 1 (structural: each twin's
weights self-normalise to unit uniform-growth response via N_iad_*, so the import PENETRATION
RATIO is constant in the long run unless relative prices move) and re-allocates the per-leg
covers to the like-for-like I-O import contents. Basis mapping (the §1.-17 v1 trap): the model
ib leg is io_bridge's ibx column (business GFCF ex-residential ex-general-government) — the
csv's imp_ib row is the all-GFCF average and is the WRONG object. Doorless supply-VA content
(mining/ag/dwellings content of demand) is now NEVER charged to imports: it is a disclosed
wedge until it gets Stage-M/O-class doors (a separate ruling). Net product taxes were already
never charged (§1.-13). Derivation + predicted per-leg covers (0.94–1.02, dispersion = the
energy twin's data-free French allocation + the ig proxy below):
research/model_build/accounting_identities/wedge_residual_legs_2026-08-07/derive_iad_import_basis.py

### mu_iad_e_c — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2262.*

PACKAGE A energy twins: each wp1044 energy content x the SAME AU/FR factor as its non-energy
twin — the chi_iad_ih/chi_iad_x precedent extended to every leg. No AU energy-by-leg source
exists (estimate_trade_imports.m:7-9: the repo has a fuel PRICE index only), so the AU factor
on total imports is the disclosed allocation assumption. The twin is scale-invariant (its
weights divide by N_iad_e), so only the ALLOCATION across legs moves.

## mu_iad_ig

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2236.*

mu_iad_ig FLIP (2026-08-07, the §1.-18 fifth-pass follow-up, bundled with the chi_xdd adoption —
the dims-moving change it was standing by for): the ig slot now carries its OWN I-O import
content imp_gi = 0.263295 (io_bridge :111) instead of the mu_iad_ib (imp_ibx 0.313865, +19%)
proxy. Censused −0.3% persistent total (register §1.-18 fifth pass). Energy twin scaled by the
Package A convention (same wp1044 ib energy content x imp_gi/0.276 — no AU energy-by-leg source
exists; allocation assumption disclosed as for every other leg).

## n_exp

*parameter. Lifted 2026-08-12 from `dynare/gates/check_bk.m` pre-lift L44.*

tolerance = Dynare's qz_criterium (1e-6), NOT 1e-9: unit-root accumulators inside
coupled loops evaluate with O(1e-8) QZ fuzz (e.g. p_Qg_level @1.000000015, T0.6) and
are NOT explosive roots; Dynare's own BK count uses the same criterion. (2026-06-11)

### n_ib — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2123.*

ln_QN_g netting :~2614. DERIVED = io_bridge n_ibx 0.016901 x s_n.
⚠ PHASE 1: this no longer doubles as the govt-investment leg -- that is n_gi below.

## na_resid

*parameter. Lifted 2026-08-12 from `dynare/gates/levels_ss.m` pre-lift L49.*

(a) expenditure great ratios -- HARD assert the national-accounts identity ------------------
NB (audit H2 2026-06-10): the LIVE yhat_dom routes only the market-input slice of G
((1-w_nm_g)*w_g) into the demand GAP; the own-production slice (w_nm_g*w_g) enters GDP via
non-market POTENTIAL (dln_y_star_nmk, theta_g_nmk). The full-weight identity asserted here
remains the correct NATIONAL-ACCOUNTS identity — the live model now carries all of it again
(market gap + non-market level), so this assert and the model agree about G/Y.

## nm

*parameter. Lifted 2026-08-12 from `dynare/pins/repin_irf.m` pre-lift L230.*

nm{reg+1}: index 2 = REGIME=1, index 3 = REGIME=2. The pre-2026-07-12 cell had the two
labels SWAPPED (HYBRID numbers printed under the full-MCE header and vice versa) -- caught
by cross-checking against the eigenvalue-signed check_bk_report_regime{1,2}.txt (n_exp=11
is unambiguously full-MCE). True ordering: HYBRID deeper/slower than full-MCE -- the
forward-looking real side sees through the temporary shock, matching FR-BDF wp736 Fig 6.2.2.

## nm_shocks

*parameter. Lifted 2026-08-12 from `dynare/gates/check_bk_var.m` pre-lift L79.*

{shock, label, economic target size}
col 3 = gap-target override (empty = default {yhat_au, s_gap}).
T9 2026-07-04: + PERMANENT ToT with FULL gap-target coverage. The FEER seam this line originally had to
exclude s_gap for (the -alpha_s_nfa*nfa_gdp leg held a permanent ~+0.68%/pp s_gap wedge) was believed
CLOSED the same day by the nfa_bar re-plumb: the FEER reads the NIIP net of its commodity-trend-implied
permanent level.
⚠⚠ THAT CLOSURE CLAIM IS WITHDRAWN 2026-08-11 (M7 FIX-A). "s_gap reverts under eps_tot_perm too" was
TRUE OF THE MEASUREMENT BUT FALSE OF THE MECHANISM: s_gap reverted because the FEER leg, carrying the
REGIME=0-only 4.44x accumulation, was a strong enough stabiliser to SUPPRESS a wedge the other s_gap
legs produce. Weaken the leg and the wedge appears; remove it entirely and the wedge is LARGER still
(+0.0538% -> +0.0868% -> +0.1134% as alpha_s_nfa goes x4.44-gain -> FIX-A -> 0). The nfa_bar re-plumb
did fix what it claimed about the phi_fo slice; it did not close the seam. See NM_REV_EXEMPT_S below.

## nv

*parameter. Lifted 2026-08-12 from `dynare/gates/check_bk.m` pre-lift L72.*

UNITS FIX (2026-07-03, deep-review M4): nfa_gdp is now uniformly PERCENT-class (pp of GDP)
after the tb_gap/reval x100 bridges in au_pac.mod -> scale by sc ONLY (no x100), like pi_*.

### okun_coeff — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1361.*

⚠ PROVENANCE CORRECTED 2026-08-10: CALIBRATED (contraction 7%); free OLS -0.0839
(t=-3.22). Read WITH rho_u_gap: the pair implies a LONG-RUN belief Okun elasticity of
-0.71 pp-of-u per pp-of-gap (was -1.32, i.e. ~3x the conventional 0.3-0.5, before
rho_u_gap was re-estimated on 2026-08-10). The live model has no Okun law at all
(u_gap is structural, = -ln_n_level + phi_lfp*lfp_gap), so this pair has no live
counterpart and has never been checked against one.

## omega_en

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L5116.*

imported-fuel weight in the energy-CPI level target, t=+15.95. The single
most consequential number in this pass: the old specification implied a
long-run level response of 0.066 to a permanent fuel-price shift, this is
5.5x larger and 31x better determined. EG-ADF -1.641 (not formally
cointegrated -- disclosed, same posture as consumption and exports).

## omega_food

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L5097; `dynare/au_pac.mod` pre-lift L5105.*

===== XM-Q (2026-08-09): the ECB-MC level-ECM parameters for the two LIVE CPI sub-components.
Estimated on AU data, two-step Engle-Granger, homogeneity imposed:
data/pac_blocks/estimate_cpi_ecm_and_pic_lag.m -> results_cpi_ecm_and_pic_lag.txt
SUPERSEDED AND DELETED HERE: delta_food_piQ = 0.2831 and delta_energy_pm = 0.0660 [superseded].
Both were contemporaneous inflation-rate loadings in equations that had no price level at all;
they are not re-tuned, they are structurally replaced by omega_food / omega_en, which are the
same channel expressed as a LONG-RUN weight in a target the component error-corrects onto.

A$ commodity weight in the food-CPI level target (t=+10.29). Step-1a free
levels regression: a_dom +1.0099 (t=+35.60), a_com +0.0628 (t=+4.07);
EG-ADF -3.085 on the residual, the strongest cointegration evidence in the
deflator block (cf. -1.542 consumption, -1.841 exports, both of which the
repo proceeded on).

## p3_names_list

*parameter. Lifted 2026-08-12 from `dynare/gates/check_nl.m` pre-lift L144.*

---- P3 (scoped nominal-block probe): +0.5 all three blocks on the 8 nominal-block vars ----
A uniform 3-block perturbation zeroes every Delta-p~ AT the perturbed point, so the piQ row
moves via the PRICE columns (d piQ / d p_i(t) = share(-1)/100), not the share columns -- a
future "improvement" that perturbs a single block changes what is being tested; don't (closure 1.4).

## p_energy_star_level

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L4202.*

ENERGY target = ECB-MC eq.40 exactly: (1-omega)*yed + omega*(energy import price). Both
legs trend at pi_ss_au, so the convex combination does too and no de-drifting is needed.
p_M_e_level is the model's energy-import deflator and the data analogue estimated on is
ABS 6457 MPI fuels (SITC-3, series 6013004) -- the same object. omega_en = 0.3656 (t=+15.95),
i.e. the AU retail energy basket carries 5.5x the imported-fuel weight the old leg implied.

## p_food_level

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L4745.*

XM-Q: the four new CPI-component level objects. De-trended SS = 0 like every other
*_level here, which is also what makes both EC gaps exactly zero at the steady state.

## p_food_star_level

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L4186.*

FOOD target = domestic VA price + omega_food x the A$ commodity price RELATIVE to it. The
commodity level is driftless (SS=0), so it must enter as a deviation from pQ_level_nm_cyc
for the target to trend at pi_ss_au and the EC gap to be stationary -- the p_X_star_level
idiom, not the convex form used for energy below. omega_food = 0.1171 (t=+10.29).

## params_list

*parameter. Lifted 2026-08-12 from `dynare/pins/irf_uncertainty_bands.m` pre-lift L156; `dynare/pins/irf_uncertainty_bands.m` pre-lift L197.*

% --- Step 3: parameter inventory + SE table ---------------------------------
Transmission-relevant estimated parameters (C18 spec):

b0_c   : ECM speed consumption.  SE = 0.0686 (classical OLS; results_hac_tstats.txt)
Note: bootstrap block SE = 0.0138 is likely understated (chi-clamp); classical used.
b0_ih  : ECM speed housing inv.  SE = 0.0767 (classical; results_hac_tstats.txt)
kappa_pac_ih reminted analytically per draw.
b0_n   : ECM speed employment.   SE = 0.0365 (classical; results_hac_tstats.txt)
b0_pQ  : ECM speed VA price.     SE = 0.0566 (classical; results_hac_tstats.txt)
alpha_i: Taylor inflation coeff. SE = 0.10   (calibration uncertainty; sub-Taylor finding)
omega_lh: REMOVED from the draw list 2026-08-10 (XM-F). It was drawn as an ESTIMATE with
SE 0.072 (a delta-method shortcut off results_mortgage_anchor.txt). Two things
changed: (a) that estimate is retired -- it came from the posted-Standard rate
vintage on which NEITHER anchor leg was identified, so the 0.8829 it centred on
was a ratio of two insignificant coefficients; (b) omega_lh is now IMPOSED at 1,
the boundary of its own support, so there is no estimation uncertainty to
propagate. Leaving it in would have been worse than cosmetic: the baseline is
read LIVE from M_.params but the cap column is a literal 0.99, so every draw
would have been clamped BELOW the production value and the fan would no longer
be centred on the production IRF -- the exact defect the 2026-07-25 live-baseline
fix was introduced to remove. DISCLOSED CONSEQUENCE: the C18 fan no longer spans
uncertainty about the mortgage-anchor composition. It is a calibration now, and
the honest place for that uncertainty is a sensitivity run, not this fan.
rho_lh : mortgage smoothing.     SE = 0.0690 (0.7917/11.48, Newey-West, discounted vintage;
results_financial_block_xm.txt S2b). Was 0.0387 off the retired vintage's
classical t=20.65 -- the HAC SE on the corrected series is ~1.8x wider, so the
fan's mortgage leg widens rather than narrows despite one parameter leaving.

kappa_w: UNITS FIX (see header). Production kappa_w = 351.7.
Relative SE = SE_raw/coef_raw = 0.2003/0.1793 = 1.117 (OLS results_hac_tstats.txt).
Perturbation: MULTIPLICATIVE around 351.7:  351.7 * max(0, 1 + 1.117*randn()).
SD = 1.117*351.7 = 393. Draws: max(0, Normal(351.7, 393^2)). Right-skewed (mean~450,
median~484 in MATLAB rng(20260723)), ~15-18% truncated to 0 at the zero floor.
Range is [0, ~1200]; NOT [150,560] (that claim was arithmetically incorrect).
Secondary note: OLS raw slope (0.1793) differs from the production slope (0.3432) --
different LHS/regressand vintage, see the provenance correction at the top of this file;
the relative SE is the best-available uncertainty measure for the rescaled parameter.

sigma_nm: CES sub. elasticity.   SE = 0.12 (Bayesian posterior SD; ces_2026_calibration_nm.mat)
-> cascades to gamma_ulc_nm, gamma_uck_nm (alpha_nm = 0.35 fixed)

2026-07-25 (NEXT_STEPS 1.3): baselines are now read LIVE from M_.params instead of
being hardcoded. The hardcoded column had gone stale at the 2026-07-24 fix-fleet
promotion (b0_ih 0.2974 -> 0.5397), so every draw was centred on a parameter vector the
production model no longer used and the fan was not centred on the production IRF. The
SE / floor / cap columns are estimation-side and are unaffected by promotions, so they
stay as literals with the provenance documented above.

## pattern

*parameter. Lifted 2026-08-12 from `dynare/gates/check_gn_residuals.m` pre-lift L306.*

Search the text array for an ASSIGNMENT LINE "param_name = value;".
Returns the numeric value, or NaN if not found.

⚠ THE ANCHORING AND THE TERMINATING ';' ARE LOAD-BEARING, and were added 2026-08-09
after this parser silently returned NaN for b0_ih for a full day. The old pattern was
unanchored ('%s\s*=\s*([0-9.-]+)'), so it matched the FIRST occurrence anywhere in the
.mod text -- including inside a COMMENT. au_pac.mod:2347 (XM-H3, committed 2026-08-09)
contains the prose "here b_ph_ih/b0_ih = 0.144." and the old pattern captured "0.144."
-- trailing full stop included, because '.' is inside the character class -- which
str2double turns into NaN. The .mod is a file whose comments discuss its own parameters
by name; any text-scraping parser over it MUST require a real assignment.
'^\s*'  : the name must OPEN the line (kills every in-comment mention)
';'     : the value must terminate as an assignment (kills captured punctuation)
Values are literals here; expression-valued assignments are not parsed by design.

### pcm_f_level — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L3246.*

P6 (2026-08-08, trade F4): the competitor-price leaf DISCIPLINED — drift tied to US trend inflation and
commodity prices instead of a pure shock-defined RW, so world inflation/commodity shocks reach AU import
prices through the general competitor-price channel, not only through FX and fuel. beta_pcmf_us = 1
(competitors carry world inflation one-for-one; theory-imposed), beta_pcmf_com = 0.10 (commodity input
share of the manufactures-dominated competitor basket; CALIBRATED-DISCLOSED). (pibar_us-pi_ss_us) is
%/q -> visible /100 bridge; dln_pcom already fraction. The RW innovation eps_pcm_f is retained —
permanent-vs-transitory neutrality of the leaf (see the pm_ne comment block) is unchanged.

## phi_fo

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2184.*

mining foreign liabilities (A3539070F, $736bn Jun-2025) vs 5204 mining net capital stock
-> implied ~0.71 (range 0.58-0.81); see research/blocks/labour/PHIFO_ANCHOR_2026-07-24.md. (Earlier
"5352 ballpark" attribution was wrong -- 5352 has no industry split.) C19: IRFs robust 0.6-0.8.

## phi_mcapex_nmk

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2129.*

STAGE J: the non-market mirror of the mining-capex add-back. Assigned HERE, not next to
phi_mcapex_dom, only because the parameter block is sequential and this needs n_ib. At
chi_mcapex = 0 it is exactly 0 and the dln_Q_nmk_dem term it multiplies vanishes bitwise.

## pi_au

*variable. Lifted 2026-08-12 from `dynare/pins/repin_irf.m` pre-lift L129.*

pi_au is PERCENT-class (%/quarter) -- shock-scale only, NO x100 (two-class units doctrine;
the pre-2026-07-12 pin printed +11.163% here, a x100 display bug -- true value ~+0.112 %/q).

## pi_au_peak

*parameter. Lifted 2026-08-12 from `dynare/gates/check_bk.m` pre-lift L63.*

NOMINAL-BLOCK bound (added 2026-06-22, D6): pi_*/i_* are PERCENT-class (percent/quarter)
-> scale x sc ONLY (no x100). The yhat/s_gap gate bounds the REAL/FX block but is blind to
the price/wage block; the D6 belief restore over-amplified the backward-regime nominal
response ~10x (CPI -0.03->-0.29 %/q, wage -0.08->-1.00 %/q, wage cumPL -1%->-35%) while
yhat barely moved -> a defect the old gate sailed past. Bound peak quarterly CPI + wage.

## pi_au_v

*parameter. Lifted 2026-08-12 from `dynare/gates/check_bk_var.m` pre-lift L56.*

NOMINAL-block peaks (D6, 2026-06-22): pi_*/i_* are PERCENT-class (percent/quarter) -> NO x100.
The yhat/s_gap bounds are blind to the price/wage block; bound peak quarterly CPI + wage too.

## pin_q

*parameter. Lifted 2026-08-12 from `dynare/pins/irf_uncertainty_bands.m` pre-lift L433.*

PIN CHECK -- read the pin LIVE from CURRENT_IRF_PINS.txt (2026-07-25, NEXT_STEPS 1.3).
The old hardcoded (-0.339 @Q7) predated two promotion cycles, so the check was comparing
the fan against a pin the model had already superseded. Falls back to the computed
baseline trough if the pin file cannot be parsed, and says so in the report.

## repin_irf.m:L99

*block. Lifted 2026-08-12 from `dynare/pins/repin_irf.m` pre-lift L99.*

TWO-PHASE REPORT (2026-08-11). The monetary s_gap response is two-phase in EVERY regime -- an
appreciation trough then a depreciation hump -- so a single "peak" line reports WHICH PHASE IS
BIGGER, not the sign of the response. That ambiguity is exactly what let a wrong-signed
production pin (+0.745%% @Q20) ship for several re-pin cycles. Both phases and their ratio are
now published; the ratio is the quantity check_bk_var.m/check_bk.m ratchet as fx_phase_ok.

## repin_irf.m:L150

*block. Lifted 2026-08-12 from `dynare/pins/repin_irf.m` pre-lift L150.*

---- remaining conditional shocks (NEXT_STEPS 1.2: were cited from "paper section 17") ----
scalings per the CONVENTIONS block at the head of this file: target size in native shock units.
(Previously cited extract_irf_numbers.m, removed in the 2026-07-27 cleanup.)

### q_iad_cnr — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2139.*

1.217874786879 — leak includes net product taxes, which are never
charged to imports; §1.-13). Import intensity of a NON-RENT
consumption dollar, relative to average.

### q_iad_xnr — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2153.*

res and oth sub-legs share the within-x residual factor after the farm
leg's exact imp_xag charge is netted (derive_iad_import_basis.py — the
res charge is 0.9616 x imp_xres and oth is 0.9616 x imp_xoth, the strain
left by the energy twin's allocation). Disable = 1.

## q_iad_xoth

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2339.*

DERIVED supply-basis relative intensity — do not type. PRECISION FIX 2026-08-07 v2:
the divisor is the COMPILED import content per export dollar (through the N_iad
self-normalisation and the beta_m_* elasticities), not the raw mu sum — the first
form under-charged the farm leg 14.2% (0.1214/$ vs the ruled 0.1416/$; measured in
iad_export_calibration_v2.txt). With this divisor the farm charge is 0.141590 exactly.

## regnum

*parameter. Lifted 2026-08-12 from `dynare/gates/check_bk.m` pre-lift L602.*

--- C5 (2026-07-11, AUDIT_FINDINGS.md Finding 5, item ii): per-regime report filenames.
Previously this ALWAYS wrote the single file check_bk_report.txt regardless of which regime
was actually run -- gate_all_regimes.sh ran R0/R2/R1 in sequence through this same file and
then `git checkout --`'d it back to whatever was last committed, i.e. the full-MCE (R1) run's
evidence was generated then immediately discarded, and the committed file's regime provenance
depended entirely on which regime someone happened to run+commit last (the exact REGIME=1-vs-
HYBRID mislabel the audit found). Now: ALWAYS write a regime-labeled file, and additionally
mirror to the canonical check_bk_report.txt ONLY for the default regime (HYBRID/REGIME=2), so
existing "check_bk_report.txt = HYBRID" references stay valid without ever risking a silent
overwrite by a non-default run.

## rev_ok

*parameter. Lifted 2026-08-12 from `dynare/gates/check_bk.m` pre-lift L593.*

reversion: the old test compared |end| to the abs-max of the SAME vector (holds
identically — a diverging IRF passed). Real tests: yhat must come back inside
frev x its EARLY-window peak; nfa_gdp is I(1) so it must CONVERGE (flat tail,
|last - last-8| small), not revert to zero (it legitimately shifts level).

## rho_food

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L5111.*

was a CALIBRATED 0.40 [superseded]; now estimated at t=+5.75 and, pleasingly,
almost exactly where the calibration guessed.

## rho_g_belief

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1161.*

ESAT-BVAR REFIT 2026-08-10, ADOPTED (register §1.-33 ruling 1). WAS 0.8823, which was
a CALIBRATION mis-tagged as an estimate: contraction 4%, i.e. it was the 0.90 prior
mean, while the free OLS on the same design is 0.5969 at t=8.19 (se 0.073) -- the
operative prior sd (0.02) was 3.6x TIGHTER than the data's own standard error and sat
4 se's from the estimate. Doctrine: "estimate speeds" and "never impose a stylised
fact against a significant estimate". Fixed at source by the rule now enforced in
estimate_esat_bvar.m -- a persistence prior may not be tighter than its own OLS se --
which lifts this row's data contraction 4% -> 33%. Half-life 5.5q -> 2.3q.
MATERIAL: b_g_gap carries the model's second-largest PV loadings (pv_i_uip +0.753,
pv_r_lh_gap +0.638, pv_i +0.568), so this re-prices the term structure. Kept in sync
with all six dynare/aux/*.mod generators; h_pac + all five pv_* literals regenerated.

## rho_ib_aux

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L5003.*

in c_hat. 1.0 = the household income-ratio layer of the target is PERMANENT income, exactly as in every
reference: FR-BDF wp736 eq.59 and update eq.33-34 (c* = alpha_0 + PV(y_H - ybar) + ybar + alpha_1*rate gap),
ECB-MC/ECB-BASE eq.6/5 (the target's income arguments are eyh^L/eyh^T/eyh^P, expected PERMANENT incomes,
operationally built as trend x exp(PV of the output gap + PV of the income-ratio gap + PV of the share gap),
ecb-mc.pdf p.70). AUSPAC built pv_yh with the full VAR/MCE machinery in both regimes but spent it only on the
reporting trend dln_c_star_bar — the live target read the REALIZED lagged ratio gap. IMPOSED at the theory
value 1.0 (coefficient policy: impose theory targets), disclosed. 0.0 restores the pre-2026-08-09 form; the
dial is exact because pv_yh = (1-beta_c)*yh_ratio_hat + beta_c*pv_yh(+1) is normalised to reproduce a
permanent yh_ratio_hat shift one-for-one, so LONG-RUN CONTENT IS UNCHANGED at any a_c_pv and only the
dynamics of anticipation move. Expected to DEEPEN the forward regimes — the register's "MCE now SHALLOWEST"
flag is precisely the absence of live PV terms in the largest demand block.

## rho_ibm_aux

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1110.*

MINING-investment PAC (pac_ib_m) frozen belief-VAR h-vector — generated by aux/aux_business_inv_m.mod (Route B1, 2026-06-25).

## rho_ih_aux

*parameter. Lifted 2026-08-12 from `dynare/aux/aux_housing_inv.mod` pre-lift L71.*

dl MIGRATION (Phase 4, 2026-06-06): STRUCTURAL housing target (D1 template / FR-BDF flexible
accelerator wp1044 Eq 67): ih_hat = rho*ih_hat(-1) + (1-rho)*(1.0*income - sigma_h*real-user-cost),
sigma_h=0.26 (the AU-identified user-cost/income elasticity ratio, results_housing_investment_
structural.txt). Encoded via the existing slots: a_ih_y=(1-rho)*1.0 (UNIT income elasticity, theory),
a_ih_i=-(1-rho)*sigma_h and a_ih_pi=+(1-rho)*sigma_h (so a_ih_i=-a_ih_pi => real rate i_gap-pi_au_gap),
a_ih_u=0 (drop the reduced-form unemployment loading). Tobin-Q stays in the host (b_ph_ih). h_pac_ih
regenerated from this companion (the proven D1 pipeline).

## rho_lh

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2366.*

XM-F2 (2026-08-10): MORTGAGE-RATE VINTAGE CORRECTION. The incumbent trio (rho_lh 0.7996,
omega_lh 0.8829, spread_lh 0.6851) came from results_mortgage_anchor.txt, estimated on RBA F5
FILRHLBVS — the posted *Standard* variable rate, a list price. Australian banks discount it
heavily, so it is not the rate borrowers pay and not the concept ECB-MC's DE_HH_L_IHN uses
(MIR outstanding rates). Measured: FILRHLBVS overstates F6 FLRHOOTA (outstanding, owner-
occupier, all institutions) by 0.5485 %/q = 2.19 pp p.a. on the 2019Q3+ overlap — comparable
to the whole of spread_lh. Register P5_ADJUDICATION §3 recommended imposing omega=1 on
institutional grounds and re-deriving the other two; never done. Re-estimated on the two
correct-concept vintages (results_financial_block_xm.txt S1-S2, Newey-West):
* INCUMBENT vintage reproduces the register's finding exactly — NEITHER leg identified
(cash t +1.26, 10Y t +1.13), so 0.8829 was a ratio of two insignificant coefficients.
* DISCOUNTED (FILRHLBVD, n=86, 2004Q2+): cash +0.4158 (t +2.10), 10Y -0.0160 (t -0.18)
-> implied omega = 1.0401.
* OUTSTANDING (FLRHOOTA, n=25, the ECB-MC concept): cash +0.4402 (t +8.08), 10Y -0.0453
(t -1.32) -> implied omega = 1.1147.
On BOTH correct vintages the cash leg is identified and the 10Y leg is WRONG-SIGNED and
insignificant, so omega_lh = 1 is now DATA-SUPPORTED, not merely institutional — and it puts
AUSPAC on PEER-B's form (finblock:108, rsvir = rcash + rsvir_spread) and the RBA Bulletin's
one-for-one first stage. ECB-MC keeps a long-rate weight because euro-area mortgages are
substantially fixed-rate; Australia's are not. CAVEAT (disclosed): a fixed-rate tail exists
(~15%, ~20% in 2020-21) but is not identifiable here — no positive 10Y leg survives on any
vintage. rho_lh/spread_lh re-derived under omega=1 on the discounted series (longest
correct-concept sample): rho_lh 0.7917 (t +11.48), spread_lh 0.6183 %/q = 2.47 pp p.a.
The vintage correction BARELY MOVES the smoothing (0.7996 -> 0.7917) — the F1 "slowest
mortgage pass-through of the five models" finding is a property of the AU data, not of the
bad vintage. DW = 0.65 on the restricted regression (as on the incumbent's 0.56): residual
autocorrelation persists, so rho_lh remains the weakest-identified of the three.

## rho_n_aux

*parameter. Lifted 2026-08-12 from `dynare/aux/aux_employment_nm.mod` pre-lift L74.*

Aux regression coefficients (Phase W posteriors)
dl MIGRATION (Phase 4 §2.4, 2026-06-06): STRUCTURAL trend-labour-FOC target (FR-BDF DE_OLNN).
Desired employment tracks output + the demographic trend only (the MPL=w/p relation is double-pinned
via the wage Phillips, so the real-wage term lives there, not here). The level labour-FOC does NOT
cointegrate on AU data (DW=0.32) so the elasticity is IMPOSED, not estimated:
a_n_y = (1-rho_n_aux)*1.0 = 0.257  -> UNIT long-run output elasticity (theory; was 0.094 reduced-form).
Labour hoarding (sub-unit short-run response) is carried by the slow EC speed b0_n and the short-run
b5_n*yhat term, NOT by the target elasticity. The three reduced-form cyclical proxies are dropped from
the target (they are not structural labour-FOC drivers): a_n_i=a_n_pi=a_n_u=0. a_n_pop=1.0 kept (unit
demographic). h_pac_n_nm regenerated from this file (proven D1/housing offline pipeline). Strong speed
b0_n=0.4798 (t=12.8) kept — do NOT write back a slow LR speed (the export-block lesson).

## rho_pc

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L4884.*

XM-Q: consumer-price inflation PERSISTENCE, t=+17.02 full / +17.06 post-1993
(0.6866) -- the largest t-statistic in the price block, and the model had no
persistence at all. Register §4.8's own recommended next step.

## rho_pm_ne

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2346.*

DERIVED three-way residual — do not type. Blend form so chi=0 returns q_iad_xnr EXACTLY
(no float round-trip); at chi=1 the class-weighted average intensity stays 1:
w_x_res*q_iad_xres + w_x_ag_val*q_iad_xag + (1−w_x_res−w_x_ag_val)*q_iad_xoth == 1,
so the LEVEL calibration (mu_iad_x, chi_iad_x) is preserved. The level re-derivation
flagged here as post-adoption work LANDED as Package A (§1.-18, imp basis throughout).
Non-energy import deflator (from aggregate pi_m, 95% share)

## rho_qm_belief

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1954.*

BELIEF-companion mining/US posteriors (ESAT-BVAR 2026-07-03; wired 2026-07-09). Used ONLY by the b_*
shadow companion (b_q_m_gap, b_yhat_us) so the pv_*/h_pac_* literals it mints are self-consistent; the
STRUCTURAL rho_qm/psi_qm_wd/lambda_q_us are unchanged. Kept in sync with dynare/aux/*.mod (check_belief_sync).

## rho_to

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L5181.*

AR(1) on the Hamilton(8,4) gap of log national count (ABS 6432 T2, 2003Q3-2026Q1, N=79)
gives 0.771 (t=10.6) -- 0.75 is within 1 SE. See research/blocks/households/STAMP_DUTY_ELASTICITY_2026-07-24.md.

## rho_u_gap

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1450.*

ESAT-BVAR REFIT 2026-08-10, ADOPTED (register §1.-33 ruling 1). WAS 0.9123, which was
the 0.946 prior mean at 9% data contraction, not a measurement; free OLS 0.8003 at
t=17.76 (se 0.045). Same fix as rho_g_belief (:1143): the prior width now respects the
coefficient's own OLS se, lifting contraction 9% -> 33%. Half-life 7.2q -> 3.6q.
MATERIAL: b_u_gap is 55.4% of pv_i's variance (register §5.22) -- the single most
PV-load-bearing persistence in the companion, and the one that had carried the most prior.
SIDE EFFECT, and a good one: read with okun_coeff (:1257) the implied LONG-RUN belief
Okun elasticity falls from -1.32 to -0.71 pp-u per pp-gap, i.e. from ~3x the conventional
0.3-0.5 band to just outside it. okun_coeff itself is NOT changed here (it is separately
prior-dominated at 7% contraction and belongs to a different, still-owed ruling).

## rho_wtH

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L5198.*

Wage+transfer income channel for rule-of-thumb consumers.
B9 estimation 2026-07-24 (estimate_household_income_block.m, ABS 5206): rho promoted; the
three cyclical loadings adjudicated individually -- see each line.

## rho_yh_aux

*parameter. Lifted 2026-08-12 from `dynare/aux/aux_consumption.mod` pre-lift L76.*

Aux regression coefficients (L2 / Phase B posterior — already in production)
dl MIGRATION (Phase 4 §2.3, 2026-06-06): ECB-BASE structural consumption target (ECB-MC DE_HH_OCOR /
Ando-Modigliani PIH): desired consumption tracks PERMANENT INCOME (the human-resources analogue,
yh_ratio_hat) minus the REAL user cost (i_gap-pi_au_gap), keeping the tax/transfer disposable-income
channel (a_c_PAYG, the DE_HH_DIRT analogue), and dropping the reduced-form current-income/unemployment
proxies. Encoded via the existing slots:
a_c_i = -0.043, a_c_pi = +0.043 (a_c_i=-a_c_pi => real rate; rate sensitivity = identified -0.043 kept).
a_c_y = 0 (drop current income; PIH tracks permanent — HtM current-income is in the host b_HtM).
a_c_u = 0 (drop reduced-form unemployment). Strong speed b0_c=0.2307 kept. h_pac_c regenerated here.
a_c_yh = 0.419 (D2, 2026-06-23): ECB-Base/FR-BDF UNIT perm-income elasticity (1-rho)*1.0, IMPOSED as the
theory target. HISTORY: was 0.10, calibrated down because the unit "BROKE Blanchard-Kahn (edim 5->7)"
on an OLD model vintage (yh_ratio_hat output gain ~1.71 -> feared explosive consumption-output multiplier).
Re-tested 2026-06-23: that constraint NO LONGER BINDS (VAR max|eig|=1.000, all 3 regimes PASS nom_ok=1).
The feared amplifier is TAME (+10% on the monetary output IRF, -0.35->-0.39; prices unchanged: flat AU
price-Phillips) because yh_ratio_hat is the income/output RATIO gap = WEAKLY cyclical (a_yh_y=0.12).

## check_nl.m:L89

*block. Lifted 2026-08-12 from `dynare/gates/check_nl.m` pre-lift L89; `dynare/gates/check_nl_fwd.m` pre-lift L47.*

============================================================================================
W1.M3 -- probe replacement. The OLD scoped pn/pd probe needed ASYMMETRIC ln_K_nm/ln_N_eff
deltas because the CES depends on the DIFFERENCE K-N; a uniform delta left the CES row
undetected. The random full-vector probe below moves K-N generically -- do not replace it
with a hand-picked list again.
============================================================================================

---- W1.M14: P1 full-vector random census probe (same mechanism as check_nl.m; scope here is
census + PF correctness only -- no P2/P3/P4, no payload/scenario). NOTE: the N5 lead-check
used in check_nl.m does not apply here -- this gate's model IS forward (forward_ok above
requires a large lead Jacobian by construction), so a near-zero-lead assertion would be a
category error, not a nonlinearity check. The OLD scoped pn/pd probe needed ASYMMETRIC
ln_K_nm/ln_N_eff deltas because the CES depends on the DIFFERENCE K-N; a uniform delta left
the CES row undetected. The random full-vector probe moves K-N generically -- do not replace
it with a hand-picked list again. ----

## s_COE

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L3511.*

XM-F 2026-08-10, DISCLOSED FAMILY GAP (not a defect to fix blind): ECB-MC's equity spread
DE_SCOE loads the expected output gap like its other five (eq.49). AUSPAC's is a pure AR.
It stays a pure AR because AUSPAC has NO cost-of-equity series — ECB-MC infers theirs from
a Hasia-Fuller dividend-discount model (wp3119 A.3.1), machinery this repo does not have.
Wiring an unestimated cyclical loading into the WACC (s_COE carries w_COE=0.5, the largest
weight) would move the investment user cost on no AU evidence. Left acyclical, disclosed.

## scen_lines

*parameter. Lifted 2026-08-12 from `dynare/gates/check_nl.m` pre-lift L281.*

============================================================================================
W1.M12 -- permanent-ToT SCENARIO (band-exempt, dual percent/sigma labelled). NOT an IRF; NOT
comparable to CURRENT_IRF_PINS.
============================================================================================

## sg0

*parameter. Lifted 2026-08-12 from `dynare/pins/repin_irf.m` pre-lift L134.*

-- commodity->FX IMPACT profile + sign guard (M6, 2026-07-26) --
Peaks alone do NOT pin this channel: M6 was a WRONG-SIGN impact response in the forward regimes
that self-corrected by Q3, while the Q13 peak stayed positive and unremarkable. A peak-only pin
misses that entirely, which is half of why M6 survived ~7 weeks (the other half was that this
file emitted no eps_pcom lines for REGIME=1/2 at all -- now fixed in the forward-regime loop).
So pin the early quarters explicitly and guard the sign.

## share_n_nm

*parameter. Lifted 2026-08-12 from `dynare/gates/levels_ss.m` pre-lift L41.*

PART-C fix (2026-07-25): the compiled SS (au_pac.mod L3640) loads the term
premium at (1-omega_x) per leg, not tp_ss flat -- this script's wacc formula
was missing that factor (pre-existing, surfaced by re-running the diagnostic).

## sigma_nm_base

*parameter. Lifted 2026-08-12 from `dynare/pins/irf_uncertainty_bands.m` pre-lift L254.*

The two-step derivation: 0.3432 * 100 / 0.0976 = 351.7
0.3432: CALIBRATED-DISCLOSED contemporaneous slope (%/q per pp u_gap; TRUE provenance
constrained OLS 3829d8b 2026-05-30, NOT the ESAT-BVAR -- see file header)
*100:   fraction->percent bridge (u_gap is fraction class)
/0.0976: lambda_pv PV normalization (companion-simulated pv_u_gap scale)

## theta_dem_nmk

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2176.*

theta_dem (closure devices at the chi_* block). Was symmetric 0.05 with the market again
since the 2026-08-02 growth-form adoption (during the brief level-form hours the market
value was 0.15 and this deliberately stayed 0.05 — no accelerator-strength reader closes
a loop through yhat_nmk_dem; register §1.-4).

## theta_fw

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L5219.*

financial-wealth gap process + its composite weight kappa_fw.
XM-P4 (2026-08-09): the fin-wealth stock now ACCUMULATES. rho_fw and omega_sav are RETIRED
(kept declared, unused by the live equation) and replaced by theta_fw/s_fw — see fwstock_gap.
This is the P4 design of the 2026-08-08 run, which was implemented, gate-REJECTED at every
persistence on the full-MCE CPI bound, and reverted byte-clean. The bound had 0.6% of headroom
then; the XM consumption re-wiring (C1/C3/C5) returned it to 10.2%, and P4 now passes.
Design + the original rejection record: research/comparators/cross_model_comparison_2026-08-08/P4_SPEC.md
rho_fw (0.802) and omega_sav (0.10) are DELETED, not zeroed: unlike alpha_c_w/alpha_c_r — which
still multiply live TERMS and are kept at zero for traceability — these two multiplied nothing at all
after the accumulation rewrite, and a superseded name that still parses is exactly the hazard the
project's staleness doctrine names. find_dead_names.py reported omega_sav dead; both go.

## theta_kq

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1991.*

XM-B1 (2026-08-09, business-investment family re-read): user-cost loading inside the Tobin-q
capital gap. DERIVED, not calibrated. PEER-A's q is MPK/user-cost (A3b) and PEER-B's is
cash-flow-rate/cost-of-capital (7.investblock.prg:194) — both carry the user cost in the
DENOMINATOR. AUSPAC's lambda_kacc leg imported the numerator only, which made it a pure damper
on the rate channel. Requiring the block's long run to reproduce the CES answer
k = -(sigma/(1-alpha))*rKB for ANY lambda_kacc pins theta_kq = sigma_nm/(1-alpha_nm) exactly:
0 = b0(alpha*k - sigma*rKB - k) + lambda*(-theta_kq*rKB - k)  =>  k = -(sigma/(1-alpha))*rKB.
Assigned AFTER alpha_nm (above) and sigma_nm (:1127) — order matters.

### theta_nfa — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1564.*

theta_nfa -- stock-EC on NIIP/GDP. 0.05 -> 0.025 (C2, 2026-08-11), PAIRED with alpha_s_nfa
0.002 -> 0.000844. Neither may be edited without the other; see the K-locus note below.

★★ THE BOUND IS THE NO-PONZI CONDITION, NOT A BK DEVICE -- and the previous comment here got the
reason wrong. It said theta_nfa keeps the model "BK-safe UNDER THE FORWARD JUMPERS". Measured
(diagnostics/theta_nfa_sweep.m, all three regimes): REGIME=0 has nsfwrd = 0 and fails at exactly
the same threshold, so this has nothing to do with jumpers. With the chi_nfa_i interest leg,
nfa_gdp's AR coefficient is 1 - theta_nfa + chi_nfa_i*(i_ss+tp_ss)/100, so theta_nfa = 0 is not a
unit root but an EXPLOSIVE one -- net interest compounds on an unstabilised position. The binding
constraint is
theta_nfa > chi_nfa_i*(i_ss+tp_ss)/100 = 0.5*1.3491/100 = 0.006745
confirmed to SIX DECIMALS: at theta_nfa = 0 the measured max|eig| is 1.006745. BK fails at 0.000
and 0.005 (one extra explosive root in every regime) and holds from 0.01 up. This is the same
object as FR-BDF's stability condition c > (ibar-g)/ibar, imposed on the stock instead of derived
from the consumption function -- i.e. the family's requirement in a different location, NOT an
arbitrary patch. That materially rehabilitates the device; what it does NOT do is pin the level.

★★ WHY 0.05 MOVED. AU NIIP/GDP, 1988Q3-2026Q1: AR(1) rho = 1.0078 (se 0.0150); a unit root is not
rejected and the point estimate is ABOVE one. No comparator error-corrects the stock at all
(ECB-BASE eq.67 and ECB-MC eq.62 are pure accumulations, peer AU models D38 accumulate flows into
stocks, FR-BDF has no BoP block and stabilises through the MPC). theta_nfa = 0.05 implied a NIIP AR
of 0.9567 -- 3.4 se BELOW the data. The DATA point estimate is inadmissible (it violates the bound
above), so this is a CALIBRATION WITHIN AN ADMISSIBLE BAND, disclosed as such per the coefficient
policy, not an estimate. Admissible and within 2 se of the data is theta_nfa in (0.006745, 0.029].
0.025 sits inside it at 1.74 se, keeps a 3.71x margin over the no-Ponzi bound, and leaves an
effective half-life of 37.6q so the stock is still SETTLED well inside the gates' Q400 tail window
(10.6 half-lives). Going lower buys data proximity at the cost of both margins: at theta_nfa = 0.010
the half-life is 212q and the stock is effectively I(1) inside a gap system, which the standing
never-route-I(1)-into-a-gap ruling forbids in spirit.

⚠ THE EFFECTIVE SPEED IS theta_eff = theta_nfa - chi_nfa_i*(i_ss+tp_ss)/100, NOT theta_nfa.
The old comment's "1/theta_nfa = 20" flow->stock multiplier was wrong on its own terms: the true
figure was 1/0.043255 = 23.1. It is now 1/0.018254 = 54.8. That gain is still an artefact of the
device rather than a measurement -- do not read any FEER elasticity built on it as data-supported.
research/blocks/trade_fx/bop_netlending_2026-08-11/, research/blocks/trade_fx/theta_nfa_scoping_2026-08-11/.

### theta_rer_com — lifted 2026-08-12

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1527.*

measured value at which a permanent ToT shock is REAL-NEUTRAL at theta_dem=0 (LR yhat_au
zero-crossing; research/model_build/ll_production/theta_zero_closure_2026-08-08/DIAG_DIALS.txt PANEL B; end/peak
0.018 at Q400). The :2595 real-neutrality claim was previously enforced by the drain.
nfa_reval -- MEASURED 2026-08-11, register ticket 5.39 CLOSED and its proposed 4x rescale REFUTED.
The old provenance ("~45% of GDP net foreign-currency exposure", an ANNUAL-GDP-class figure sitting
beside quarterly-GDP-class flow legs) implied nfa_reval should be 0.45*4 = 1.80. Direct measurement
says otherwise. Regressing the ABS 5302 T2 "changes in position reflecting exchange rate changes"
line on the TWI change, in the model's own quarterly-GDP class, gives 0.384 (se 0.062, t 6.20,
R2 0.205, n=151; AUD/USD basket 0.358, se 0.048, t 7.43). 0.45 sits ~1.1 se from that estimate and
is NOT rejected; 1.80 is 22.8 se away and IS. So the value stays and the provenance is replaced by
the estimate. TIMING MATTERS: the quarter-AVERAGE TWI attenuates this to 0.213 (t 2.62) because the
stock is end-of-quarter -- use end-of-quarter FX. ⚠ CAVEAT, not a defect to fix here: the ABS "price
changes" component is negatively correlated with the FX component, so fx+price together give ~0.014
(t 0.14) -- i.e. the NET valuation effect on the NIIP is statistically zero, and this leg models the
FX translation channel only. Offsetting it would need a global equity-price state the model lacks.
research/blocks/trade_fx/bop_netlending_2026-08-11/D1_bop_facts.py sections 3 and 7.

## tr_H_fisc

*variable. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L4132.*

tr_H_fisc: the FISCAL (tau_G-rule-driven) component of tr_H_real_gap — same AR(1) law, forced by the
consolidation leg alone (superposition twin, exact by linearity). Purpose: RICARDIAN NETTING — the
forward permanent-income objects (c_hat tilts, yh_inc_agg) read tr_H net of this component, so only
hand-to-mouth consumption (the backward b_HtM_tr leg) responds to fiscal-timing transfers, while
Ricardian households internalise the government budget (transfer cuts ~ future tax relief). Without
this, MCE agents front-load the anticipated consolidation path through the forward c_hat expectation
and the 100bp CPI response breaches the nominal-plausibility bound (measured -0.156%/q vs 0.15 bound;
P1 baseline already at -0.148, so ANY forward-priced fiscal transfer channel breaks it). Family
alignment: FR-BDF's transfer channel is likewise the NON-Ricardian (RoT) side of consumption.

## aux_consumption_dd.mod:L52

*block. Lifted 2026-08-12 from `dynare/aux/aux_consumption_dd.mod` pre-lift L52.*

-----------------------------------------------------------------------
trend_component_model: targets = the I(1) trend; the other eqtag is the diff()-
form belief error-correction (cointegrating) equation. The PAC HOST (eq_dln_c_pac)
is NOT in eqtags. eqtag ORDER is load-bearing (companion-matrix row/col ordering).
-----------------------------------------------------------------------

## aux_pQ_nm_dd.mod:L60

*block. Lifted 2026-08-12 from `dynare/aux/aux_pQ_nm_dd.mod` pre-lift L60.*

-----------------------------------------------------------------------
trend_component_model: targets = the I(1) trend(s); the remaining eqtag(s)
are the diff()-form error-correction (cointegrating) equations. The PAC HOST
(eq_piQ_pac) is NOT in eqtags (pilot gotcha #2). eqtag ORDER is load-bearing
(companion-matrix row/col ordering).
-----------------------------------------------------------------------

## try

*variable. Lifted 2026-08-12 from `dynare/gates/check_trend_consistency.m` pre-lift L51.*

Restore discipline: M_ is a script-workspace variable under -batch, not a true MATLAB
global, so an onCleanup handle capturing a nested function that reads `global M_` would
not see this workspace's M_. Use try/catch around every override-dependent step instead:
the guarantee (restore before exit, on ANY path) is the requirement, the mechanism is not.

## u_star_ss

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L1371.*

kappa_unm RETIRED 2026-06-24: the NAIRU->potential pass-through is no longer an additive shifter; the NAIRU now
enters effective labour supply (dln_emprate in ln_N_eff/ln_Leff_cyc) and the CES delivers the labour-share impact.

## au_pac.mod:L5315

*block. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L5315.*

calibrated to the MEASURED std of demeaned dln partner-import demand
("demand addressed to Australia", data/wdr_observable_q.csv,
1994Q2-2026Q1: std 2.681%/q, AR(1)=0.280) — the old 0.005 guess
under-scaled world-demand shocks 5x. Mean 1.251%/q vs g_world=g_y
0.75: the BGP tie STANDS; the observable maps to deviations
(demeaned). AR(1) persistence is a P5 candidate (respecification).

## aux_pQ_nm.mod:L122

*block. Lifted 2026-08-12 from `dynare/aux/aux_pQ_nm.mod` pre-lift L122.*

-----------------------------------------------------------------------
var_model declaration: equation order defines the companion-matrix Φ
row/column ordering. Must match the state order assumed by
au_pac.mod's pac_expectation_pac_pQ definition.
-----------------------------------------------------------------------

## au_pac.mod:L2586

*block. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2586.*

nobody has bought yet, NET of the farm-export door (netted 2026-08-05).
EXPENDITURE SIDE ONLY. See the Stage M block at the equation.

## au_pac.mod:L2691

*block. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2691.*

⚠ DISCLOSED DIVERGENCE (XM-F6, 2026-08-09): with beta_phy = 0 (income, retired), beta_phuc = 0 (user cost,
retired) and beta_rent_ph = 0 (rents, BK-infeasible), the house-price TARGET ph_eq reduces to
-theta_uc*uc_trend - theta_stamp*tau_stamp_gap. AUSPAC's house price is therefore momentum (rho_ph = 0.51)
+ real rate (alpha_ph_r = -0.83) + scarcity (alpha_ph_hd = 0.85) around a slow trend anchor, with no income,
rent or user-cost level target. ECB-MC eq.59 targets rp^H* = alpha + beta_1*yh - beta_1*kh + beta_3*uc^HP —
income, the housing STOCK at the same coefficient with opposite sign (an inverted demand curve), and the user
cost; PEER-A builds its Q on RENTS net of a vacancy rate and rental tax. Note AUSPAC carries p_Qdw_level (rents)
live and does not use it here. The beta_rent_ph reason is a genuine stationarity constraint of the gap
architecture, not an oversight — but the resulting thinness of ph_eq is a real divergence and is recorded as
one. NB XM-H3 did NOT hit this hazard: loading the relative-price LEVEL into the reverting ih_hat left
max|eig| essentially unmoved (R2 1.090898 -> 1.090871), so the near-unit-root problem is specific to the
I(1) rent, not to level-price targets generally.

## au_pac.mod:L2589

*block. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2589.*

exported (domestic feedstock/refining/gas), the exact mirror of iv_ag.
EXPENDITURE SIDE ONLY. See the Stage O block at chi_ivm.

## au_pac.mod:L2618

*block. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2618.*

XM-Q (2026-08-09): + the four ENERGY/FOOD CPI level objects. Until now the two live CPI
sub-components had no LEVEL anywhere in the model, which is the whole defect ECB-MC eq.40/41
and eq.43/44 exist to prevent: a price with no level cannot error-correct, so a PERMANENT
world energy price shift reached the AU energy CPI only as a decaying blip. They join this
group because they trend at pi_ss_au exactly like every other deflator level here.

## var_yhat_nm

*equation. Lifted 2026-08-12 from `dynare/aux/aux_business_inv_nm.mod` pre-lift L127; `dynare/aux/aux_consumption.mod` pre-lift L143; `dynare/aux/aux_employment_nm.mod` pre-lift L131; `dynare/aux/aux_housing_inv.mod` pre-lift L119; `dynare/aux/aux_pQ_nm.mod` pre-lift L153.*

P3.1 (overlap demote/alias): the belief-VAR state is yhat_b (a clean AR
following yhat_au's law); the structural aggregate yhat_au is DEMOTED to a
non-var_model variable (identity below) so it can appear contemporaneously
in the PAC host without being a var_model self-reference. Bit-identical now;
in P3.6 only yhat_b's law is rewritten (to carry yhat_nm + q_m_gap beliefs).
P3.6: belief carries yhat_nm (non-mining gap) + q_m_gap (mining gap, real AR); yhat_au = combination alias.

P3.1 (overlap demote/alias): the belief-VAR state is yhat_b (a clean AR
following yhat_au's law); the structural aggregate yhat_au is DEMOTED to a
non-var_model variable (identity below) so it can appear contemporaneously
in the PAC host without being a var_model self-reference. Bit-identical now;
in P3.6 only yhat_b's law is rewritten (to carry yhat_nm + q_m_gap beliefs).
P3.6: belief carries yhat_nm (non-mining gap) + q_m_gap (mining gap, real AR); yhat_au = combination alias.

P3.1 (overlap demote/alias): the belief-VAR state is yhat_b (a clean AR
following yhat_au's law); the structural aggregate yhat_au is DEMOTED to a
non-var_model variable (identity below) so it can appear contemporaneously
in the PAC host without being a var_model self-reference. Bit-identical now;
in P3.6 only yhat_b's law is rewritten (to carry yhat_nm + q_m_gap beliefs).
P3.6: belief carries yhat_nm (non-mining gap) + q_m_gap (mining gap, real AR); yhat_au = combination alias.

P3.1 (overlap demote/alias): the belief-VAR state is yhat_b (a clean AR
following yhat_au's law); the structural aggregate yhat_au is DEMOTED to a
non-var_model variable (identity below) so it can appear contemporaneously
in the PAC host without being a var_model self-reference. Bit-identical now;
in P3.6 only yhat_b's law is rewritten (to carry yhat_nm + q_m_gap beliefs).
P3.6: belief carries yhat_nm (non-mining gap) + q_m_gap (mining gap, real AR); yhat_au = combination alias.

---------------------------------------------------------------
E-SAT core equations (pure-VAR form, lagged-only RHS)
---------------------------------------------------------------
P3.1 (overlap demote/alias): the belief-VAR state is yhat_b (a clean AR
following yhat_au's law); the structural aggregate yhat_au is DEMOTED to a
non-var_model variable (identity below) so it can appear contemporaneously
in the PAC host without being a var_model self-reference. Bit-identical now;
in P3.6 only yhat_b's law is rewritten (to carry yhat_nm + q_m_gap beliefs).
P3.6: belief carries yhat_nm (non-mining gap) + q_m_gap (mining gap, real AR); yhat_au = combination alias.

## var_yhat_nmk_gap

*equation. Lifted 2026-08-12 from `dynare/aux/aux_housing_inv.mod` pre-lift L140.*

P4.2 (belief flip): the two new gaps now carry their REAL estimated AR(1)
laws (were P4.1 4-state-COLLAPSED clones of yhat_nm's law). ph_gap &
G-routing are realized-side free drivers, NOT in the belief, so the belief
laws are pure AR(1): rho_nmk=0.2134 (near-acyclical, beta_nmk=0), rho_dw=0.945.

## w_F_ss

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2429.*

P2 (2026-08-08, fiscal F3): AU steady-state vector from in-repo ABS data (5232 T28 / 5512 GFS / 5206),
replacing FR-BDF's France-verbatim wp736 eq.123-125 values (were: w_F -2.8, w_G -1.6, w_N 0.08,
tau_F 0.026, tau_G 0.16, tau_N 0.00026). All ratios to QUARTERLY GDP (w_G -0.9 = -22.5% of annual).
Derivation + series IDs: research/comparators/cross_model_comparison_2026-08-08/phase0/au_fiscal_ss_vector.md.
CALIBRATED-DISCLOSED. Known caveat: the satellite closure forces SS NIIP=0 -> households absorb +7.9
(measured ~6.7-7.35), disclosed there. w_N_ss=0: ABS folds NPISH into households; sector goes inert.

## w_nm_g

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L2117.*

PHASE 1 (2026-08-04): 0.581727 -> 0.577098 on the corrected I-O basis (see the m_c block).
★ keep SYNCED with io_bridge; HARD CONSTRAINT w_nm_g*w_g <= w_qn_nmk (govt own-production
VA is a subset of the non-market industry).

## xdd_absm

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L3930.*

PEER-B-RESIDUAL crowd-out (ADOPTED 2026-08-07): I-O-tied mining-content absorption of domestic final demand
(raw-basis mn_* rows; rent zero-content on the c leg; mining capex rides the average ib bundle at mn_ibx —
chi_mcapex=1 philosophy). Demand-side disposal of the x=y−e identity; supply side is iv_m (Stage O/O-CAP).

## yf_H

*parameter. Lifted 2026-08-12 from `dynare/au_pac.mod` pre-lift L4064.*

+ tau_G — government transfers now REACH the household sector (previously leaked to b_ROW).

## ys

*parameter. Lifted 2026-08-12 from `dynare/gates/check_bk_var.m` pre-lift L21.*

--- steady state: oo_.dr.ys is the SS the solver actually used (oo_.steady_state is
NEVER populated by stoch_simul — the old gate read it, got the driver's zeros vector,
and the "max|steady_state| = 0" check could not fail; audit H3 2026-06-10). The real
test is the STATIC RESIDUAL at dr.ys: the model equations must hold there. ---


### Check-E-shielded blocks — distilled 2026-08-12

These passages survived the first lift only because they contain the words `report-only`/`reporting-only`, which the lift refuses to drop blind (a marker that survives only in prose is a guard that has silently stopped guarding). Each was distilled by hand instead: the live claim stayed in `au_pac.mod` **verbatim**, and the argument and measurement record are here.

#### ln_Q_nonfarm

NON-FARM measures = aggregate minus farm. yhat_nonfarm is REPORT-ONLY (the employment trend is pure labour supply since 2026-06-23; comment fixed 2026-07-03 Tier-3);
ln_Q_nonfarm/ln_N_nonfarm/dln_prod_nf are report-only.

#### kappa_xq

The drain is REPLACED by four family-pedigree closure devices (chi_* block above kappa_xq):
gradual wdr capacity absorption + Dutch-disease RER (theta_rer_com) + gap-priced long rates
+ cyclical import leakage. History: 0.15 level-form hours 2026-08-02, then 0.05 (§1.-4).

#### iv_gap

INVENTORIES / stockbuilding: iv_gap = cyclical changes-in-inventories/GDP rate (FRACTION class, 0.01=1pp; class label fixed 2026-07-03), AR(1) with a weak
procyclical accelerator. Wired report-only into yhat_E/sd_gap.

#### eps_u_meas

MEASUREMENT-EQUATION residual on the report-only measured-unemployment mapping (2026-07-28).

#### a_ih_uc

magnitude the retired a_ih_i carried (see the block at a_ih_i). [SUPERSEDED: was 0.0,
"RETIRED: composite user-cost LEVEL not AU-identified ... report-only". That is a
statement about AU identification, not about the channel — ECB-BASE ESTIMATES this
elasticity at -0.16 and calls it "statistically significant and economically important",
and FR-BDF at -0.071. Doctrine permits imposing a theory target where the local estimate
is insignificant; it does not permit calling a live family channel "report-only".]

#### theta_yed

SEPARATELY IDENTIFIED -> EMPIRICAL_ISSUES Issue 3. ⚠ CORRECTED 2026-08-11: this note
used to read "AU is FLAT (kappa_pi=-0.015, t=-0.27, results_cpi_phillips)" [superseded].
That estimate was (a) produced by a LENGTH-aligned regression that misdated its price
legs by five quarters (date-aligned: -0.0517, t=-1.06) and (b) NEGATIVE ONLY BECAUSE
COVID WAS UNCONTROLLED. Ladder now shipped in results_cpi_phillips.txt: +COVID dummies
+0.0878 (t=1.28); no dummies -0.0517 (t=-1.06); pre-COVID +0.0758 (t=0.94); COVID-only
-0.2065 (t=-2.17, the ONLY significant row, N=20). Flatness was never established;
non-identification was. Nothing about theta_yed's imposed value changes -- it is a
report-only ECB benchmark either way -- but do not cite "AU is flat" from here.

#### lfp_gap

Driven leaf: LIVE at phi_lfp=0.5 into u_gap (W3.2 re-activation) AND feeds the report-only u_meas_rep. (Old "gated" comment reversed the truth; fixed 2026-07-03 Tier-3.)

#### tbn_gdp

⚠ WHAT THIS BLOCK DOES NOT MODEL, measured 2026-08-11 on ABS 5302 T1 (1988Q3-2026Q1, % of ANNUAL GDP):
    current account    -3.50      goods & services   -0.25
    primary income     -3.21      secondary income   -0.04
Australia's current account is almost ENTIRELY the primary-income deficit: |primary| is 12.9x |G&S|.
This block builds its CA out of the -0.25 component and proxies the -3.21 one. Of that -3.21, the
net-interest leg (-1.81) is now carried by chi_nfa_i in inc_out_gap below and the equity/dividend
residual (-1.40) by the phi_fo mining-dividend leg. Neither is a full income account: there is no
secondary-income leg (small, -0.04) and no compensation-of-employees leg. Sizing before extending:
the equity leg is CORRECTLY specified off mining profitability rather than off a stock, because
equity income does NOT scale with the net foreign equity stock (t -3.18, R2 0.07, PERVERSE sign) —
which is also how PEER-A D17 writes it (dividends off the return on capital, not a fixed yield).

#### tau_G

P2 (2026-08-08): rule re-derived to the FR-BDF wp736 eq.125 FLOW form — feedback on the net-lending
flow b_G (deficit -> transfers cut), NOT the stock gap. The old kappa_debt_fiscal*(w_G(-1)-w_G_ss)
stock leg was an unfaithful transplant whose LR gain (kappa/rho_stab_1 = 0.5) was harmless while the
block was report-only but EXPLOSIVE once live through the P1 transfer channel (1/tau_G_ss elasticity
x persistent stock deviations under the P2 debt identity: check_bk_var max|eig|=1.0738). Under the
flow rule the stock stabilises through the identity's nominal-growth erosion (~0.9863/q), which is
exactly FR-BDF's design ("this rule... ensure[s] that its net financial asset-to-GDP ratio is stable
in the long run"). rho_stab_2 = 0.1 = FR-BDF's calibrated value. In gap space the eq.125 constant
erosion term nets out (b_G SS=0), leaving the deviation form below. alpha_tauG_y cyclical leg kept
(AUSPAC addition, small).
... plus a SMALL target-form stock leg (kappa_wG_stab, inside the rho_stab_1 smoothing -> LR gain =
kappa_wG_stab, NOT kappa/rho): the gap-space translation of eq.125 loses the level-anchoring content
of FR-BDF's (W/Y)*gn constant (b_G is a gap object), and with cp_gap LIVE on the stock no family
precedent closes both the debt identity and a premium loop — flow rule + erosion alone leaves the
premium-stock-demand loop at max|eig|=1.0073 (measured). kappa_wG_stab=0.05 CALIBRATED-DISCLOSED.

#### w_G

P2 (2026-08-08, fiscal F1): DEBT IDENTITY replaces the rho_wealth_smooth pull-back (which was an
invisible off-model consolidation absorbing ~55%/10y of any deficit). Deviation form is mandatory in
gap space (b_G is SS=0, so the ratio-level identity would need a nonzero SS primary balance). The
exp(-(g_y+pi_ss_au)/100) factor is the FR-BDF wp736 eq.120 nominal-growth denominator correction —
g_y and pi_ss_au are %/q class, hence the visible /100 bridge; quarterly erosion ~0.9863. Stability
is the tau_G rule's job (rho_stab_2 flow feedback; the stock stabilises through the erosion factor,
FR-BDF design). Other sectors (w_F/w_H/w_N)
keep the smoothing law — report-only, out of P2 scope (documented asymmetry).

#### pi_au_food

⚠ THE BANNER HERE USED TO READ "(report-only, zero feedback)". THAT WAS FALSE FOR TWO OF THE SIX
AND IS CORRECTED (XM-P5, 2026-08-09). pi_au_food and pi_au_energy are LIVE: :2392 builds pi_au from
them at w_cpi_food=0.17 and w_cpi_energy=0.07, so 24% of headline CPI is generated right here, and
pi_au drives pi_au_gap -> the Taylor rule (:2388), the inflation attractor pibar_au (:2432), the
house-price real rate (:3346), both user costs, and every PAC target that carries a pi_au_gap leg.
The rent leg (w_cpi_rent*(pibar_au + pi_Q_dw), 6.5%) is live too, inside :2392 itself.
GENUINELY report-only, and the only three that are: pi_au_trad, pi_au_nontrad, pi_au_trim.
This is the third .mod comment-claim of this class found false; check_structural_claims.py (Check E)
does not catch it because the claim is a BANNER over a group, not a per-variable claim, and the two
live members sit under the same banner as the three dead ones.

#### yh_dis_rep

P1 (2026-08-08, fiscal F5): REPORTING-ONLY household disposable-income bridge — the share-weighted
receivable income gaps (normalized w_sav shares; receivable-only + wt_H transfer-double-count caveats:
research/comparators/cross_model_comparison_2026-08-08/phase0/saving_ratio_diag.md) minus a unit-loading PAYG payable
leg [approximation, disclosed]. Purpose: one aggregate whose cyclical elasticity can be confronted with the
government-side alpha_bG_y=0.30 revenue proxy — the two automatic-stabiliser calibrations were previously
unrelated. yh_dis_rep feeds nothing live (reporting-only).


### Over-long trailing comments — trimmed 2026-08-12

The head of each trailing comment stayed on the code line (it is the description, and the published appendix harvests it); the narrative tail is here, keyed by the name the comment sits on.

#### beta_u

*`dynare/au_pac.mod` L1176.*

PROVENANCE CORRECTED 2026-08-09: this is an OKUN-EQUIVALENCE CALIBRATION (beta_i/|okun_coeff|), NOT an OLS estimate - the previous 'NATIVE OLS value' tag was false as provenance ('NATIVE' only ever meant native units after the B13 Phase-1 bridge). It is now CORROBORATED by direct single-equation estimation: 0.582-0.671 ex-ELB, 0.536-0.730 pre-COVID, u-gap leg t_NW -4.4 to -6.3 (research/comparators/cross_model_comparison_2026-08-08/p5/monetary_f1/f4_results_taylor_rule.txt).

#### chi_m_cyc

*`dynare/au_pac.mod` L1339.*

PEER-B value, AU-CONFIRMED (P5, 2026-08-09 — the owed §1.-21 rider is DISCHARGED): free re-estimation on the model's own gap object gives chi_hat=+0.513 (se 0.617), i.e. 0.50 sits AT the profile minimum (nested F=0.00) and is not rejected in any of six profiles (max F=2.36). No significant estimate exists to override the calibration. Data also gives an UPPER bound: chi>=2.0 rejected (chi>=1.5 pre-COVID) - do not raise. Artefact: research/comparators/cross_model_comparison_2026-08-08/p5/chi_m_cyc/results_chi_m_cyc.txt

#### rho_stab_2

*`dynare/au_pac.mod` L1765.*

Replaces the removed kappa_debt_fiscal stock-gap leg (P2 2026-08-08 — see the tau_G rule comment). LIVE: tau_G -> tr_H_real_gap -> consumption, and b_G -> w_G -> cp_gap

#### alpha_tauG_y

*`dynare/au_pac.mod` L1766.*

Promotes the literal -0.05 in the tau_G rule (A6-fiscal-literal-naming 2026-07-23).

#### alpha_bG_y

*`dynare/au_pac.mod` L1767.*

Promotes the literal +0.30 in the b_G equation (A6-fiscal-literal-naming 2026-07-23).

#### pac_expectation_pac_c

*`dynare/au_pac.mod` L2051.*

P1 (2026-08-08): netting factor = a_c_y — the netting maps realized c_hat into the companion's base-free c_hat state (companion a_c_y=0, aux_consumption.mod:92), so it must subtract exactly the base loading the realized c_hat carries; the pre-F3 form hardcoded the then-unit coefficient. If a_c_y changes, this term tracks it automatically.

#### ln_c_level

*`dynare/au_pac.mod` L2058.*

MOVED here from the reporting-only dln_c_star_bar. P1 (2026-08-08): +alpha_c_wb real wage-bill growth leg (FR-BDF-update WP1044 pattern: Dlog real wages+employment reaches consumption); (pi_w-pi_c)/100 = visible %->fraction bridge, diff(ln_n_level) already fraction; SS-zero (pi_w_ss=pi_c_ss=pi_ss_au, gamma_w=0); additive leg, NOT a belief state -> documented seam, no h_pac_c regen from this leg (DSR/dep precedent). XM-C2 (2026-08-09): the rule-of-thumb regressor now carries TRANSFERS as well as wages — the whole family's RoT income is wages PLUS government transfers, never wages alone (FR-BDF-update WP1044 eq.35 beta_2*Dlog[(W_H + TG_H)/P_C - ytilde]; ECB-BASE eq.B.41 / ECB-MC eq.7 theta*D(yh^L + yh^T), ECB-MC code DE_DLYHLT = log((DIRL+DIRT)/(DIRL(-1)+DIRT(-1))); PEER-B hhblock:90 c(8)*dlog(total real income)). Scaled by w_sav_T/w_sav_L = the transfer-to-wage income-share ratio, so the ESTIMATED per-dollar MPC alpha_c_wb=0.1834 is carried across unchanged and the wage leg keeps exactly its estimated loading (doctrine: never impose against a significant estimate). diff(tr_H_real_gap) is fraction-class growth like the other two terms — no bridge needed; SS-zero. This is the GROWTH-form transfer channel, distinct from the level-gap b_HtM_tr leg, and it is where fiscal transfers are meant to bite (P2 tr_H_fisc doctrine: fiscal timing reaches hand-to-mouth consumption, not the forward permanent-income objects) [superseded]

#### c_hat

*`dynare/au_pac.mod` L2064.*

P1 F3 (2026-08-08): tilts in RECOMPOSITION form (x_j - yh_inc_agg) — balanced income moves add zero tilt (transient-budget Sum(eta)=1), recompositions tilt by relative propensity; the b_HtM*(x-yhat_au) SR legs are the in-model precedent. XM-C1 (2026-08-09): the WEALTH leg joined the recomposition — a_c_w now multiplies (wealth_gap - yh_inc_agg), completing the ECB-MC OCOR identity (ecb-mc.pdf p.70 code: log OCOR = log TWR + Sum_j beta_j*(log EDIR_j - log TWR), so eta_D = 1 - Sum beta_j EXACTLY). Re-anchored on income (AUSPAC's wealth is a stationary gap, ECB-MC's TWR is I(1)) the same identity reads c* = logY + Sum eta_j*(x_j - logY) + eta_D*(W - logY) — algebraically ECB-MC's equation, written around the other anchor. PEER-B corroborates independently (hhblock:90 carries wealth as the wealth/INCOME RATIO, not a free level). Before: a balanced income+wealth rise moved c_hat by 1+a_c_w=1.119; now exactly 1.0. XM-C3: +a_c_yh*a_c_pv*(pv_yh - yh_ratio_hat) = the EXPECTED-minus-CURRENT income tilt. At a_c_pv=1 the ratio layer reads pure PERMANENT income (FR-BDF wp736 eq.59 / update eq.33-34 c* = alpha_0 + PV(y_H); ECB-MC builds EDIRL as trend x exp(PV(output gap) + PV(income-ratio gap) + PV(share gap))); at 0 it is the pre-2026-08-09 realized-gap form. SS-zero both sides, and both revert under permanent shocks -> a_c_y=1 trend absorption UNTOUCHED. pv_yh/wealth_gap/yh_inc_agg are host-only (not belief-companion states) -> documented seam, no h_pac_c regen (same pattern as the P1 tilts)

#### ln_ih_level

*`dynare/au_pac.mod` L2091.*

(ii) The ACCELERATOR is now b3_ih*(yhat_au - yhat_au(-1)), a CHANGE, matching ECB-BASE/ECB-MC theta^ih*(Dy_t - Dybar_t) and FR-BDF-update's beta_2 on D(output gap). ⚠ The .mod comment at b3_ih ALREADY described the regressor as "contemp Dy-ytilde" while the code carried the gap LEVEL — comment and code described different objects, and the code has been moved to what the comment (and the family) says. b3_ih is flagged insignificant, so nothing rests on the value.

#### dln_c_star_bar

*`dynare/au_pac.mod` L2698.*

(2026-07-03, deep-review M1) -- keeping them here too would double-count in reported ln_C = ln_C_star + ln_c_level

#### uc_k

*`dynare/au_pac.mod` L2702.*

XM-B3b (2026-08-09, SWITCH-GATED chi_rpk, ships 0 = OFF — see the parameter block for the measured reason): + the relative-price LEVEL leg (uc_k_ss/100)*rp_k. FR-BDF eq.65 MULTIPLIES the whole bracket by P_IB/P_Q and ECB-MC's code multiplies by DE_Y_ITD(-1)=ITD/YED; PEER-B divides cash flow by pibpt*kt(-1); PEER-A carries rkdman*piman/pkman in the q denominator. AUSPAC had the relative price's GROWTH (cg_k) and no LEVEL at all, so a PERMANENT shift in the cost of capital goods reached desired capital only as a decaying blip. That matters here more than in Europe: 1-omega_pib = 32.2% of AU business capital goods are imported (:1415), so the exchange-rate -> imported-capital-goods -> investment channel was missing outright. The loading is DERIVED, not calibrated: UC = RP*X with RP_ss=1 gives d UC = X_ss*d log RP = uc_k_ss*(rp_k/100). SS-neutral (rp_k_ss=0) => uc_k_ss unchanged, no re-derivation. XM-B4: the (1-delta_k) weight on cg_k is ECB-MC's (1-DE_BU_D_ITR/100)*DE_HGPDR and ECB-BASE eq.10's -(1-delta)*Drp.

#### inc_out_gap

*`dynare/au_pac.mod` L2834.*

BOP-1 (2026-08-11): + the NET INTEREST leg on the foreign position -- a better net asset position (nfa_gdp up) EARNS interest, so the outflow falls; chi_nfa_i=0.50 is the estimated pass-through (see its assignment). Rate written as (i_ss+tp_ss)/100 so the %/q -> fraction bridge is VISIBLE and the leg tracks i_ss/tp_ss automatically; the SS rate (not live i_10y) is deliberate -- see the chi_nfa_i scope note. SS-safe: nfa_gdp=0 at SS so the term vanishes. Reads nfa_gdp(-1), so no simultaneity with the nfa_gdp equation below.

#### nfa_gdp

*`dynare/au_pac.mod` L2836.*

⚠ NOT report-only: the "(report-only)" tag that stood here until 2026-08-11 was FALSE -- nfa_gdp drives s_gap through the alpha_s_nfa FEER leg in BOTH branches (:3512 and :3579), and Check E did not catch it (it judges 4 claims and does not match this parenthetical form). ca_gap, gni_gap and tbn_gdp ARE genuinely report-only; nfa_gdp is not.

#### ln_m_ne_eq

*`dynare/au_pac.mod` L2906.*

DELETED, not zeroed (the uc_h_gap lesson -- a live channel multiplied by zero is invisible to every guard) // non-energy import ECM target: demand index + relative prices; + chi_m_cyc (default 0): CYCLICAL import leakage beyond content -- imports overshoot the cycle (PEER-B tradeblock:217 SR sales elasticity 1.5 > LR 1; excess demand leaks offshore, import substitution cushions busts)

#### ln_m_e_eq

*`dynare/au_pac.mod` L2926.*

DELETED   // S2 FINAL (2026-07-04): RER + own-EC-residual split, mirror of ln_m_ne_eq (fuel-price switching via the p_fuel chain residual)

#### b_G

*`dynare/au_pac.mod` L3148.*

P2 (2026-08-08, fiscal F1/F4): service now on the ACTUAL stock w_G(-1), not w_G_ss (restores r-g; SS-clean, rate deviation is 0 at SS) + minimal revenue side: rate-gap x base-share legs (tau gaps are fraction-class -> no bridge; higher rate improves the balance). Instruments now reach the budget, the premium, and (via P1) transfers.

#### b2_pQ

*`dynare/au_pac.mod` L3818.*

APPLIED to yhat_nm in the clone (T7 provenance fix 2026-07-04) -- valid to the extent nm tracks the aggregate cycle

#### alpha_c_wb

*`dynare/au_pac.mod` L3984.*

[SUPERSEDED rationale: originally calibrated conservative, below b_HtM=0.32, because the level-gap HtM legs stayed and overlapped through yhat_au — those legs are RETIRED as of XM-C5, so this leg is now the SOLE rule-of-thumb channel, as in every reference.] ESTIMATED in the P5 pass and ADOPTED 2026-08-09: 0.1834 (t_NW=2.27), significant at 5% HAC in every predetermined window (0.145-0.188 over six), the imposed (pi_w-pi_c)+dln_n form passes its own test (t=0.17), and the regressor is 71% orthogonal to the rest of the equation -> doctrine says estimate, don't calibrate. Rounded to 0.18. XM-C5 re-check (2026-08-09): re-estimated on the RETIRED-b_HtM specification the leg gives 0.1914 (t_HAC 2.24) full sample, 0.1953 to-2024, 0.1424 pre-COVID, 0.1383 ex-COVID — the incumbent 0.18 sits inside every window and the shift from 0.1834 is 0.09 standard errors, so NO writeback (chasing it would be noise). Artefact: research/blocks/households/consumption_followup_2026-08-09/results_x1_consumption_sr.txt. Original artefact: research/comparators/cross_model_comparison_2026-08-08/p5/households_f6/. Monetary-IRF sign guard re-run at adoption. [superseded]

#### kappa_pac_ih

*`dynare/au_pac.mod` L4026.*

(was 0.1726 @ b0_ih=0.2974); rho_ih_aux=0.699, beta_pac=0.98


### Sentence heads reunited with their continuations — 2026-08-12

These trailing comments were the START of a sentence whose rest sat on the comment lines beneath and moved in the lift. The `.mod` keeps the completed clause; the fragment that followed it is restored here, above the continuation already filed under the same name.

#### beta_pc_m_belief (head fragment)

*`dynare/au_pac.mod` L1167.*

...a wrong-signed prior sitting at

#### kappa_w (head fragment)

*`dynare/au_pac.mod` L1207.*

...Derived:

#### beta_s_tot (head fragment)

*`dynare/au_pac.mod` L1305.*

...the DIRECT term is only ~21% of

#### theta_rer_com (head fragment)

*`dynare/au_pac.mod` L1306.*

...0.107 -> 0.214, the

#### alpha_pib (head fragment)

*`dynare/au_pac.mod` L1412.*

...the superseded estimate is

#### b_ECM_pih (head fragment)

*`dynare/au_pac.mod` L1431.*

...the superseded estimate is at

#### omega_m_imp (head fragment)

*`dynare/au_pac.mod` L1538.*

...⚠ NUMERICALLY INERT AT chi_mcapex = 1 (live):

#### n_c (head fragment)

*`dynare/au_pac.mod` L1603.*

...DERIVED (closure rescale

#### q_iad_xnr (head fragment)

*`dynare/au_pac.mod` L1623.*

...Solved so the

#### theta_dem_nmk (head fragment)

*`dynare/au_pac.mod` L1639.*

...0.05 -> 0 jointly with

#### au_pac.mod:L1900 (head fragment)

*`dynare/au_pac.mod` L1900.*

...the part of a farm-output surprise that

#### au_pac.mod:L1901 (head fragment)

*`dynare/au_pac.mod` L1901.*

...mining output produced and not

#### b2_pQ (head fragment)

*`dynare/au_pac.mod` L3818.*

...Estimated on the AGGREGATE gap;

#### a_ih_i (head fragment)

*`dynare/au_pac.mod` L3927.*

...the real-POLICY-rate pair is superseded by

#### rho_to (head fragment)

*`dynare/au_pac.mod` L3974.*

...VALIDATED 2026-07-24 on TRUE transfer counts:

#### au_pac.mod:L4062 (head fragment)

*`dynare/au_pac.mod` L4062.*

...P3 (2026-08-08, trade F1):


### Trailing comments completed by hand — 2026-08-12

Fifteen trailing comments were left mid-clause by the lift and could not be cut mechanically without losing the description. Each was completed by hand; the ORIGINAL text as it stood before the lift is recorded here.

- **`au_pac.mod` L1205** — now reads `wage own-lag persistence (constrained OLS on AENA, dln_prod-corrected estimator)`

  was: wage own-lag persistence (constrained OLS on AENA, dln_prod-CORRECTED estimator 2026-07-24;

- **`au_pac.mod` L1309** — now reads `stock-EC on NIIP/GDP -> nfa_gdp mean-reverts (stationary, half-life ~38q)`

  was: stock-EC on NIIP/GDP -> nfa_gdp mean-reverts (stationary, half-life ~38q -- this

- **`au_pac.mod` L1500** — now reads `mining utilisation response to commodity PRICE = 0 (supply/capacity-constrained)`

  was: mining utilisation response to commodity PRICE = 0 (supply/capacity-constrained;

- **`au_pac.mod` L1579** — now reads `ADOPTED at the I-O hard bound (principal's ruling)`

  was: ADOPTED at the I-O hard bound (principal's ruling 2026-08-07: "matching the data is

- **`au_pac.mod` L1602** — now reads `RETIRED from non-market potential (demand-determined rebuild)`

  was: RETIRED from non-market potential (2026-06-24 demand-determined rebuild);

- **`au_pac.mod` L1604** — now reads `BUSINESS-investment VA content (ex-residential, ex-general-government)`

  was: BUSINESS-investment VA content (ex-residential, ex-general-government) and the

- **`au_pac.mod` L1615** — now reads `= imp_cnr/imp_c (Package A import basis)`

  was: = imp_cnr/imp_c (Package A 2026-08-07; was leak-basis leak_cnr/leak_c

- **`au_pac.mod` L1705** — now reads `EC speed. CALIBRATED-BY-OLS, not "estimated and significant"`

  was: EC speed. CALIBRATED-BY-OLS, not "estimated and significant" (PROMOTED 2026-07-24

- **`au_pac.mod` L1706** — now reads `dln_m AR(1); small but estimated`

  was: dln_m AR(1) (PROMOTED 2026-07-24 A1: corrected series, t=+1.08 full-sample -- KEPT small-but-estimated,

- **`au_pac.mod` L1708** — now reads `EC speed. wp1044 Tab 3.8.7 beta2 = -0.11 on (actual - target)`

  was: EC speed. wp1044 Tab 3.8.7 beta2 = -0.11 on (actual - target); m_e_gap is

- **`au_pac.mod` L1712** — now reads `I-O import content per $ of farm exports (build_io_bridge imp_xag)`

  was: I-O import content per $ of farm exports (build_io_bridge imp_xag, 2026-08-06

- **`au_pac.mod` L1764** — now reads `target-form stock-stabilising leg in tau_G (AUSPAC stability device)`

  was: target-form stock-stabilising leg in tau_G (see the rule comment — AUSPAC device beyond

- **`au_pac.mod` L1959** — now reads `Composite housing user-cost loading in ih_hat (XM-H1, LIVE)`

  was: XM-H1 (2026-08-09): LIVE. Composite housing user-cost loading in ih_hat, at the

- **`au_pac.mod` L3827** — now reads `ECM speed on I*_H/I_H`

  was: ECM speed on I*_H/I_H (PROMOTED 2026-07-24 fix-fleet B12: sample extended 2014Q4->2023Q4,

- **`au_pac.mod` L4020** — now reads `RETIRED: wealth moved from the SR consumption equation to the LR OCOR target c_hat (a_c_w)`

  was: RETIRED: wealth moved from the SR consumption equation to the LR OCOR target c_hat (a_c_w);

# Convention: ECM target naming (added 2026-08-13)

> <!-- model-sha1: ff1c8d64c10e56147d0c5c3ae47927f6e81e47c9 | repo-head: eb2cf60 (stamp) / f5e80c6e (actual) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-13 -->

## ECM target naming

**The suffix on an error-correction target is meaningful, and it is now machine-checked**
(`dynare/aux/check_target_convention.py`, pre-commit **Check M**). This section is the
convention the guard enforces; the adjudicated inventory itself lives in
`dynare/aux/target_convention_pin.txt`.

### The rule

| suffix | role | how many | lineage |
|---|---|---|---|
| `_hat` | **PAC-block** long-run target — has a belief satellite in `dynare/aux/`, a frozen h-vector, a `kappa_*_gn` growth-neutrality term, and a Tier-3 Leg A sync obligation | 6 | FR-BDF / the PAC literature (`\hat{}`) |
| `_eq` | plain single-equation ECM equilibrium — computed contemporaneously, no satellite, no h-vector | 4 | PEER-A (`xgseq`, `idweq`, `cnrseq`) |
| `_star_level` | price-level ECM target | 8 | PEER-B (`pxgs_nc_star`, `py_nc_star`) |
| `_bar` | stochastic-trend EC anchor | 2 | — |
| `_star_gap` | gap-space trend anchor | 1 | — |
| `_target` | fiscal/policy anchor | 2 | — |
| *(unsuffixed)* | adjudicated exceptions: `ln_Leff_cyc`, `ln_Q` | 2 | — |

**`_hat` is bijective with the six PAC blocks** — `pac_c`, `pac_ib_m`, `pac_ib_nm`, `pac_ih`,
`pac_n_nm`, `pac_pQ_nm`. Check M Section 1 asserts this in both directions, so `X_hat` is a
reliable signal that X carries the whole PAC apparatus, and nothing else may take the suffix.
That is the one part of the convention with no discretion in it.

⚠ **Two idioms, not one.** The `_hat` family uses the inline-difference form
(`b0_c*(c_hat(-1)-ln_c_level(-1))`, which is also ECB-MC's own form); the trade `_eq` family
defines a first-class gap variable instead (`x_gap = ln_x_eq - ln_x_level`, then `b0_x*x_gap(-1)`)
because those gaps are read by other equations — all three feed `tb_gap`. The naming difference
tracks a real wiring difference.

⚠ **Direction is carried by the sign, not the operand order.** An EC term entering with `+` has
the target on the LEFT of the minus; one entering with `-` has it on the RIGHT
(`-lambda_ph*(ph_gap(-1)-ph_eq(-1))` — the target is `ph_eq`). This is forced by the algebra, and
missing it is how a 2026-08-13 scoping pass lost `ph_eq`, `pcom_bar`, `nfa_bar` and `h_star_gap`.

### Why not ECB-MC's `O`-prefix

ECB-MC pairs every error-correcting variable `X` with a target `OX` (`DE_HH_COR` →
`DE_HH_OCOR`). Adopting it was scoped on 2026-08-13
(`research/model_build/expectations_pac/otarget_rename_scoping_2026-08-13/`) and **rejected**. The reasoning, in full in
`FINDINGS_target_convention_premise_check.md`:

1. **The `O`-prefix carries less information than the suffixes it would replace.** It flattens
   seven semantic classes into one. In particular `o_c_level` and `o_x_level` would look
   identical while one is a PAC target carrying five pieces of machinery and the other is a
   one-line algebraic definition.
2. **ECB-MC's convention is a consequence of its data layer, not a design insight.** Its variable
   names *are* AWM/ECB warehouse series keys, so they must be positional mnemonics, so the only
   composition operator left is prefixing an unused letter. AUSPAC separates the two namespaces
   (`ln_c_level` the model variable vs `au_consumption` the data key), which is what buys it
   descriptive names and suffix composition in the first place.
3. **ECB-MC's grammar is forced by replication over a homogeneous axis.** Five countries × one
   template means names must be *computable*. AUSPAC's five industries are not a template
   (equation counts by industry are uneven — mining and non-mining market carry blocks the others
   do not), so there is nothing to generate and no free lunch from a generative grammar.
4. The scoped rename was also 2.5× larger than measured: 25 targets, not 10.

**What was adopted instead is the actual ECB-MC virtue in this area — a naming rule a machine can
enforce.** That is Check M, and it cost no model diff.

⚠ **Known drift, not fixed.** Five variables use `_hat` for something that is not a target at all
— `BLR_hat`, `MAPI_hat`, `MAPU_hat` (AR(1) smoothed indicators) and `rKB_hat`, `yh_ratio_hat`
(auxiliary companion states) — and `g_hat`'s comment calls it the govt EC target when the govt
equations actually error-correct to `ln_QN_gc_target` / `ln_QN_g_target`. Check M does not catch
these because none of them is an EC *target*, so Section 1(b) never sees them. Recorded as debt.
