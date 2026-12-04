<!-- model-sha1: b7e77fdc54fb9b326ed715d153d72bcaef8b8f2a | repo-head: bf1ff92 | flags:  | written: 2026-12-03 | revised: 2026-12-03 after the verifier's STOP (seven findings, all accepted; §11) -->
# BV_SPEC: the belief core, a dd-frame estimator (BV1), adoption and re-mint (BV2)

Programme OB, stage 1 (register §1.-1238). Record: joint b7e77fdc54fb (light RDRL1). Analyst spec, REVISION 1; nothing here has been run.
Every claim is marked [stated] (read in code or an artefact, file:line) or [inferred]. Paths are from the repo root.
`P/` means `research/model_build/programmes/open_economy_beliefs_2026-12-03/`.

**What revision 1 changed** (the verifier's seven findings, each checked against the source; §11 records the details):
(1) four more hard asserts and two more typed copies that pin the ported literals, now owned by the apply scripts, and a sweep in R1 that
fails on any literal site no script owns; (2) the satellite's names and the ×100 scale of `beta_u_belief`, with a control that can fail;
(3) K-GN replaced: the gap components' constants are functions of the minted loadings and must move; (4) SC1 replaced by a residual
identity that fails on a wrong bridge, lag or weight; (5) an HY run in stage 1 (R7b); (6) the automatic drop sequence removed: a
companion failing the 0.99 or monotone filter goes to the principal; (7) the fiscal frame corrected (the mint copy's `AU_G_GAP` varies),
the lag-1 count, §4 4.9 described as adjacent, and the null patch's byte-identity moved to R1.

## 1 Object

**1.1 Three copies of the same fifteen laws, and what reads each.** [stated]
- **The mint copy** (`auspac/blocks/belief_core_eqns.inc`, values `belief_core_vals.inc:25-77`): fifteen states under the live names
  (`AU_YHAT_NM`, `AU_I_GAP`, ...). Nine block `.mod` files include it (consumption, business_inv, dwelling, employment, prices, mining,
  supply, financial, imports); each block's `var_model` lists the core's tags (e.g. `consumption.mod:385-389`) and Dynare mints the
  `h_pac_*` loadings on it. **223** `h_pac_*_lag_1` assignments sit in the joint (`grep -cE '^\s*h_pac_\w+_lag_1 = '
  consumption_joint.mod`; revision 0 said 211, wrong).
- **The simulated copy** (`belief_state_eqns.inc`; joint `consumption_joint.mod:2548-2582`): twelve `AU_BS_*` laws, coefficients as
  literals. They read only each other plus the LIVE `AU_DPCOM`, `AU_PI_M`, `AU_PIBAR` (`:2576`). Shocks: `res_bs_i_gap` and
  `res_bs_s_gap` fire beside the live residuals (`auspac/belief_partner.m:2-3` table); `res_bs_g_gap` is never fired.
- **The typed present-value literals**, built on the REFERENCE's 23-member companion (`archive/aux/aux_consumption.mod:141-150`), not on
  the dd core: `AU_PV_I` (`.mod:2873`; `financial.mod:445-458`, `financial.m:364-366`), `AU_PV_I_UIP` (`.mod:2870`; `financial.mod:557-571`,
  `financial.m:598-600`), `AU_PV_PID` (`.mod:2789`; `apply_review_rows.m:671-674`), `AU_PV_FRB` (`.mod:2741`; table `uf_t`,
  `apply_review_rows.m:761-775`). `AU_PV_YH` (`.mod:2540`) carries zero loadings on every belief state and is not reached.
- **Every other site that types or asserts a literal value** (revision 1; found by extracting the 57 twelve-decimal numbers of the four
  joint lines and grepping `auspac/blocks`, `auspac/model`, `auspac/aux`, `auspac/probes`, `auspac/parity`) [stated]:
  - `financial.m:375-386`, control **C5**: parses `archive/au_pac.mod`'s `pv_i` literal and asserts `max|r31_coef − reference| < 1e-12`
    (`:385`). Any re-derived `AU_PV_I` aborts the financial block here.
  - `financial.m:476`, `:686`: the C7 anchors (already in revision 0).
  - `apply_review_rows.m:171-176`, **ROW 2.2**: `rkbb_ship = 0.0442`; reads `AU_PV_I`'s weight on `AU_I_GAP(-1)` and asserts
    `au_rkb_i10y·(0.25 + 0.75·w)` within 10 % of 0.0442 (`:176`). `business_inv.m:56` carries the same 0.0442 as its default.
  - `apply_review_rows.m:952`, **ROW MC5**: asserts the `AU_PV_I` line contains `'+0.206162049959*AU_I_GAP(-1)'` exactly once.
  - `apply_review_rows.m:956-959`, **ROW MC5**: the re-dated weight `0.03 + 0.97·w` walled within 10 % of 0.0442 (`:958`).
  - `apply_review_rows.m:420`, **ROW UIP**: asserts `AU_PV_I_UIP` contains `'AU_BS_YHAT_US(-1)/100*0.042706705601'` exactly once;
    `:421` the AR(0.8954) law; `:425` assigns `au_uip_us_x` with the root 0.8954 twice and `+0.193823687246/100`, "the part the literal
    already carries" (`close_out_2026-11-13/tools/a3/apply_UIP.py:12`), itself a companion-derived number.
  - `apply_review_rows.m:1195`, **ROW EU**: `eu_c`, a SECOND typed copy of the fourteen `AU_PV_PID` coefficients, used to rebuild
    `AU_PV_PID`'s history. Nothing asserts it equals `:671-674`; a re-typed `eu_pid` with a stale `eu_c` gives a history off its law.
  - Report text only: `financial.m:195` (comment), `:1409`, `:1721` (`fprintf` of 0.206162049959).
  - Probes outside the pilot and battery path: `auspac/probes/m1_prestage_probe.m:399-402`, `:430`; `auspac/probes/rkb_channel_probe.m:57`.
  - False hits of the sweep (not literals of these lines): `1.000000000000`, `0.080000000000` and the hits in `consumption.m:818`,
    `auspac_structure_pin.txt:177`, `repin_hy_row_control.m:33`, `financial.mod:428` (a comment).
- Generator: `auspac/aux/make_belief_core.py:184-185` reads every value from `auspac/ported/model_object.json`; two satellite values
  from `archive/aux/aux_consumption.mod` (`:148-149`). All five `.inc` files are stamped with the reference's sha f9bc0279.

**1.2 Readers by regime.** [stated, grep of the three generated models]
- R0 and HY: `pe_pi_gap`, `AU_HH_TARGET` (through `au_cei_on` = 1), `AU_PV_YH`, the four literals above (HY: `AU_PV_I` only of the
  four, `consumption_joint_hyb.mod:2740`), `pe_ih_hat`, `AU_IH_HAT`, `AU_UC_TREND`, `AU_DLN_PH` (through `au_dwei_on` = 1,
  `_hyb.mod:2744-2760`); plus every `pe_*` term through its minted `h`. HY simulates the twelve `AU_BS_*` laws (`_hyb.mod:2524-2546`).
- MCE: only `AU_PV_I` reads `AU_BS_*` (`consumption_joint_mce.mod:2764`); the `pe_*` terms are model-consistent recursions.
- Consequence: the forward walls W1, W2, W3e are the MCE model's (`pf_gates_auspac_report.txt` W2 lists only `PE_MCE_*` states), the
  regime this row barely reaches. **HY is the forward regime that uses the re-minted loadings**, and `dev_panel.m:13` runs R0 and MCE
  only. Stage 1 therefore adds R7b (§9), the class table in all three regimes in the workspace.

**1.3 The laws, leg by leg** (value = `belief_core_vals.inc`; reference provenance = the comment at the cited `archive/au_pac.mod` line).

| law (joint line) | leg | value | reference provenance [stated] |
|---|---|---|---|
| `AU_BS_YHAT_NM` (:2549) | own lag `lambda_q` | 0.6769 | BVAR posterior (`au_pac.mod:1117`) |
| | real rate `sigma_q` on (i − π), percent | 0.0042 | IMPOSED (`:1118`); named in the closed verdict (§8) |
| | US gap `delta`, on `AU_BS_YHAT_US(-1)/100` | 0.0033 | BVAR posterior (`:1116`) |
| | fiscal `phi_g_belief` | 0.0284 | BVAR, "contraction 51%" (`:1133`) |
| `AU_BS_G_GAP` (:2552) | `rho_g_belief` | 0.7399 | BVAR (`:1132`); the SIMULATED copy's history is zero (R352); the mint copy's `AU_G_GAP` is not (§2) |
| `AU_BS_S_GAP` (:2555) | `rho_s_belief` | 0.775 | "= live rho_s" (`:1153`); live `au_s_rho` = 0.775 compiled |
| `AU_BS_QM_GAP` (:2561) | `rho_qm_belief` | 0.6301 | NIW-SUR posterior (`:1531`) |
| | `psi_qm` (commodity price) | 0 | zero restriction (`:1533`) |
| | `psi_qm_wd_belief`, on US gap /100 | 0.0467 | NIW-SUR posterior (`:1532`) |
| `AU_BS_YHAT_NMK_GAP` (:2564) | `rho_nmk`, `beta_nmk_xed`, `beta_nmk_c` | 0.2134, 0.08, 0.12 | dedicated estimator / calibrated (`:1605`, `:1631`, `:1634`) |
| `AU_BS_YHAT_DW_GAP` (:2567) | `rho_dw` | 0.945 | calibrated (`:1602`) |
| `AU_BS_I_GAP` (:2570) | `a1_i` | 0.93 | IMPOSED, re-adjudicated 08-18 (`:1121-1130`) |
| | `a2_i` | 0 | zero restriction (`:1131`) |
| | `alpha_i_belief` on π gap(-1) | 0.0294 | BVAR conditional on a1_i (`:1154`; OLS t 1.75) |
| | `beta_u_belief` on u gap, CONTEMPORANEOUS | 0.048 | BVAR conditional (`:1162`); the satellite types it ×100 (4.80, `aux_consumption.mod:53`) |
| `AU_BS_PI_GAP` (:2576) | `lambda_pi_belief` | 0.2578 | BVAR, "contraction 7%: a calibration" (`:1165`) |
| | `kappa_pi_belief` on the four-sector gap | 5.1182 | BVAR (`:1168`) |
| | sector weights `w_qn_m/nm+ag/nmk/dw` | 0.118 / 0.6043 / 0.1849 / 0.0928 | shares, not estimated (`bc_w_qn_nm` 0.583 compiled) |
| | `beta_pc_m_belief` on (π_m − π̄) | 0.0193 | adopted 08-10 (`:1170`) |
| | `gamma_oil_belief` on `100*AU_DPCOM(-1)` | 0.0048 | BVAR (`:1171`) |
| | `alpha_pc_belief` on piQ | dropped | DATA-blocked in dd (`belief_core_decl.inc:14`); the satellite keeps −0.0002 (`aux_consumption.mod:62`) |
| `AU_BS_U_GAP` (:2579) | `rho_u_gap` | 0.8261 | BVAR (`:1246`) |
| | `okun_map` = 100·`okun_coeff`, contemporaneous | −11.43 | BVAR (`:1216`); weights 0.006637 / 0.885216 / 0.108147 |
| `AU_BS_YHAT_US` (:2582) | `lambda_q_us_belief` | 0.8954 | BVAR (`:1181`); live `au_lambda_q_us` = 0.8057 compiled |
| mint only: `AU_DPCOM`, `AU_PIBAR`, `AU_PI_M` | `rho_pcom`; `lambda_pibar`; `rho_pm`, `b_pm_s_belief` | 0.3839; 0.93; 0.223, 54.9 | estimated; calibrated; satellite |
| lag states | `AU_BS_I_GAP_LAG`, `AU_BS_S_GAP_LAG` | identities | — |

**1.4 How the reference estimated it.** [stated] `data/pac_blocks/estimate_esat_bvar.m`: a seven-row Bayesian SUR (NIW prior, Gibbs),
priors centred on the incumbent values, shrinkage 0.2, six pandemic dummies 2020Q1 to 2021Q2 (`:74`), no intercepts, `a1_i` imposed by
quasi-differencing (`:138`), retention filters `kappa_pi >= 0`, companion `max|eig| < 0.99`, monotone rate response (header `:16`).
These filters are draw-retention devices of a Gibbs sampler, not rulings. Its data are `l2_data_layer.mat`, `dataset.csv`,
`supply_data_sector.mat`: NOT the dd dbase. Sample 1993Q2 to 2024Q4, N 127 (`results_esat_bvar.matport.txt:2`). The committed results
file is the 08-18 conditional run: only `alpha_i_belief` and `beta_u_belief` equal the shipped values; the other fifteen rows differ
(e.g. `kappa_pi` 7.6102 there, 5.1182 shipped). So **no artefact on disk reproduces the shipped core** [stated, by comparing the two files].
Its `beta_u_belief` row prints the model value as 4.7976 (×100) beside the OLS 0.0869, t 4.30 (`results_esat_bvar.matport.txt:25`).

**1.5 The believed rule against the live rule.** [stated] Believed (`.mod:2570`): 0.93 own lag, 0.0294 on π gap(-1), −0.048 on u gap(t).
Live (`.mod:2585`): `au_taylor_rho` 0.92, `au_taylor_pi_r` 0.0815 on `AU_PI_GAP_TAR(-1)`, `au_taylor_u_r` −0.0273 on `AU_U_GAP(-1)`.
Long-run responses: believed 0.42 on inflation and 0.69 on unemployment; live 1.02 and 0.34 [inferred, coefficient/(1−lag)].
The typed literals read the LIVE `AU_I_GAP`, not `AU_BS_I_GAP` (`.mod:2873`, `uf_t` row 8); `AU_BS_I_GAP` is read only by
`AU_BS_YHAT_NM` (:2549) and the zero slot of `AU_PV_YH`.

**1.6 History.** [stated] Nine `AU_BS_*` histories equal their live counterparts' dbase series, two are exact lags, `AU_BS_G_GAP` is
zero (`consumption.m:564-605`, R352); `calibrateresiduals` then solves `res_bs_* = state − law` (`consumption.m:561`). The mint frame is
`auspac/data/dbase.mat` after `belief_core_dbase` (`consumption.m:268`, `:273`). In that frame `AU_G_GAP` is the cumulated, de-meaned
government-demand gap (`belief_core_dbase.m:38-50`) and is asserted to vary (`:130-133`); `AU_YHAT_DW_GAP`, when its branch runs, is a filtered dwelling-
investment series run through `rho_dw` (`:88-102`); `AU_PI_M` is its own ported law on the FX gap when the dbase lacks it (`:112-126`);
the `AU_YHAT_NMK_GAP` branch is dead since build_dbase ships the series (`:64-66`).

## 2 Candidates

- **E1 (primary): OLS, equation by equation, in the reference's structure.** Same regressors, same zero restrictions (`psi_qm` = 0,
  `a2_i` = 0, no intercept), `a1_i` imposed at 0.93 as the reference did, contemporaneous Okun and policy legs (triangular, so OLS is valid).
- **E2 (read only): SUR (feasible GLS) on the same rows.** The flat-prior system analogue of the reference's estimator. Reported beside E1.
- **E3 (not built): the reference's Bayesian shrinkage toward the ported values.** A posterior centred on the anchor cannot test the
  anchor; adoption rule 1 asks for significance against zero.
- **Rows NOT ESTIMABLE in the dd frame, kept ported and disclosed:**
  - `rho_g_belief`, `phi_g_belief`. Revision 0 said "the state is zero on history"; that is true only of the SIMULATED copy
    (`AU_BS_G_GAP`, `consumption.m:603`). The MINT copy's `AU_G_GAP` varies (§1.6), and the mint law reads it (`belief_core_eqns.inc:40-41`).
    Both stay ported because of the frozen-state verdict on `AU_G_GAP` (`auspac/aux/frozen_states_pin.txt:34`, M5/CLOSED): the
    reference mints off a FRACTION `b_g_gap` and applies to a PERCENT `g_dem_gap`, "NO CHOICE IS FAITHFUL", and reopening it "needs a
    RULING ABOUT PRODUCTION". An estimate of `phi_g` on a series whose unit class is unsettled is not adoptable here. The estimate is
    still PRINTED (IS arm G-FREE, §4) with its t, so the omitted-variable effect is on the page; a significant `phi_g` goes FOR THE
    PRINCIPAL with that verdict cited.
  - `lambda_pibar` (a trend filter, equal to live `au_lambda_pibar` 0.93); weights and steady-state constants; `sigma_q` only if
    insignificant (expected: reference OLS t 0.12).
  - Any state whose mint-frame history is the output of its OWN ported law (`AU_PI_M` when `belief_core_dbase.m:112-126` runs;
    `AU_YHAT_DW_GAP` when `:88-102` runs, its history `rho_dw`-filtered by construction): circular, not estimated. SC1 (§4) detects it as an
    identically zero residual only when the construction IS the law (AU_PI_M, AU_YHAT_NMK_GAP); the AU_YHAT_DW_GAP branch filters observed
    forcing, x(t) = rho_dw·x(t-1) + (1-rho_dw)·d(t-1), so its law residual is (1-rho_dw)·d(t-1), not zero. BV-P1 therefore excludes, by
    provenance, every row whose regressand's mint-frame history `belief_core_dbase` built (printed `CIRCULAR`), AU_PI_M under the
    FRAME-EXCEPTION excepted (fixer, 2026-12-03; §11).
- **Adoption sets.** A = every row estimate that passes the per-coefficient rule (§7). B = the subset of A whose |t against the
  anchor| is at least 1.96 (the data reject the ported value). B is tried only if A fails a clause.
- **Reads for the principal, not adoptable here:** (i) `a1_i` estimated freely (t against 0.93); (ii) the believed rule set to the live
  rule's coefficients at belief timing. Both are calibration choices the reference adjudicated (`au_pac.mod:1121-1130`).

## 3 Algebra

Unit classes [stated, `belief_core_decl.inc:25-40`]: FRACTION = `YHAT_NM`, `QM_GAP`, `YHAT_NMK_GAP`, `YHAT_DW_GAP`, `G_GAP`, `DPCOM`;
PERCENT = `I_GAP`, `PI_GAP`, `U_GAP`, `S_GAP`, `YHAT_US`, `PIBAR`, `PI_M`. Each regression is written so the fitted coefficient IS the
model-unit value in `belief_core_vals.inc`, with the bridge on the regressor:

| row | regressand | regressors (coefficient) |
|---|---|---|
| IS | `YHAT_NM − 0.0284·G_GAP(-1)` (mint frame, `phi_g` imposed) | `YHAT_NM(-1)` (λq); `−(I_GAP(-1) − PI_GAP(-1))` (σq, fraction per percent); `YHAT_US(-1)/100` (δ) |
| QM | `QM_GAP` | `QM_GAP(-1)` (ρqm); `YHAT_US(-1)/100` (ψwd) |
| PI | `PI_GAP` | `PI_GAP(-1)` (λπ); `0.118·QM(-1) + 0.6043·YHAT_NM(-1) + 0.1849·NMK(-1) + 0.0928·DW(-1)` (κπ, percent per fraction); `PI_M(-1) − PIBAR(-1)` (βpcm); `100*DPCOM(-1)` (γoil) |
| U | `U_GAP` | `U_GAP(-1)` (ρu); `0.006637·QM + 0.885216·YHAT_NM + 0.108147·NMK` at t (okun_map; `okun_coeff` = okun_map`/100`) |
| I | `I_GAP − 0.93·I_GAP(-1)` | `PI_GAP(-1)` (αi); `−U_GAP` at t (βu) |
| US, S, DW, DPCOM | the state | own lag |
| NMK | `YHAT_NMK_GAP` | own lag; `YHAT_US(-1)/100`; `YHAT_NM(-1)` |
| PI_M | `PI_M − 0.625` | `PI_M(-1) − 0.625` (ρpm); `(S_GAP(-1) − S_GAP(-2))/100` (b_pm_s) |

- **The IS row and the fiscal leg (revision 1).** The mint law reads `bc_phi_g_belief·AU_G_GAP(-1)` with `AU_G_GAP` non-zero in the mint
  frame, so the primary IS row imposes `phi_g` at its ported 0.0284 on the regressand (§2's reason). Two arms are printed beside it:
  **G-FREE** (`AU_G_GAP(-1)` added as a free regressor: `phi_g`, its t0 and t_anchor, and the shift in λq, σq, δ) and **G-OMIT** (the
  simulated copy's frame, where `AU_BS_G_GAP` ≡ 0 and the leg drops out exactly). A shift of λq, σq or δ by more than one standard error
  between the primary and G-FREE is flagged FOR THE PRINCIPAL.
- **No intercepts.** Every state is a zero-mean gap or a rate around a fixed constant. An intercept would give the companion a
  non-zero mean and shift every literal's steady state. The intercept-included fit is reported as a diagnostic.
- **The expectation constants (revision 1; revision 0's sentence was false).** The core is not constant-free: `AU_PIBAR` and `AU_PI_M`
  carry `(1−ρ)·bc_pi_ss_au` (`belief_core_eqns.inc:134`, `:150`). For every GAP component the minted constant is a function of the
  minted loadings on those two states: `h_constant = −bc_pi_ss_au·(h_AU_PIBAR + h_AU_PI_M)`. Checked on the record [stated, computed
  from `consumption_joint.mod`]: consumption component 3 (`:1422`, `:1428`, `:1430`) residual −2e-19; consumption component 2, ih
  component 2 (`:1667`), pq component 2 (`:1854`), l component 2 (`:1719`), binv component 2 (`:1545`): each 0 to 3e-20. These
  constants WILL move under adoption, and the identity is the test, not their constancy. The trending components (component 1 of
  consumption, binv, ih, l, pq) carry zero loadings on every belief-core state on the record (`:1384-1402` and analogues) and their
  constants are re-derived by ROW MC14 from the minted value (`apply_review_rows.m:987-995`, assert `:993`); they are expected unchanged
  [inferred] and reported. `h_pac_mining_constant` (`:1505`) loads levels and is re-derived by ROW MC15; reported. The
  `pac_*_growth_neutrality_correction` scalars (`:1460`, `:1511`, `:1564`, `:1686`, `:1738`, `:1874`) belong to the trending components'
  own companions and are expected unchanged [inferred].
- **Literals.** `pv = w·e'(I − βΦ)^{-1}Φ` on last quarter's states (`build_pv_var.m:56`); `AU_PV_FRB` is the 0.92-discounted spread sum
  on this quarter's states with the three near-unit-root anchors removed (`gen_uf_pv.m:19-20`, `:47`). Bridges as typed today:
  `/100` on `S_GAP`, `S_GAP_LAG`, `U_GAP`, `YHAT_US`; `100*` on `DPCOM`; `(AU_PI_M − au_pi_ss)`.
- **The US loadings stay closed forms** (rows MC2, MC9, `apply_review_rows.m:731-752`), but they hard-code the root 0.8954 at twelve
  line sites (`grep -c` = 12). They must read the root from the joint's `AU_BS_YHAT_US` line instead. The ROW UIP constant
  `0.193823687246/100` (`:425`) is the reference rule's leg of the literal's US loading, so it is re-derived from the same set's literal
  JSON, not kept.
- **The business-investment user-cost literal 0.0442** (`business_inv.m:56`; `rkbb_ship`, `apply_review_rows.m:171`) is the reduced
  form `au_rkb_i10y·(0.25 + 0.75·w)` with `w` = `AU_PV_I`'s weight on `AU_I_GAP(-1)` (0.206162049959). The house keeps it NOT
  RE-DERIVED within a 10 % tolerance (`apply_review_rows.m:948`), walled twice (`:176` on `w`, `:958` on `0.03 + 0.97·w`). With
  `au_rkb_i10y` = 0.1092588194328766 (model_facts), both walls hold only for **`w` in [0.1521, 0.2371]** [inferred, arithmetic: the
  ROW 2.2 wall gives [0.1521, 0.2600], the MC5 wall [0.1259, 0.2371]]. Record `w` = 0.2062 gives reduced forms 0.04421 and 0.04616.
  This is kill clause K-RKBB (§7); bv_pv.m prints it for every set before any pilot.

## 4 Estimation probes

**BV-P1 `bv_est.m`.**
- **Frame.** `auspac/data/dbase.mat` passed through `belief_core_dbase(dbase, pprod)`, exactly as `consumption.m:268` and `:273` build
  it: the frame the mint copy is defined in. Not `dbase_updated`. One exception, stated in the output: if `AU_PI_M` is law-generated in
  that frame, its row is read from `dbase_updated` (data, `prices.m:850`) and flagged FRAME-EXCEPTION.
- **Provenance print first.** For each of the fifteen states: first and last finite date, sd, and whether the series came from the
  dbase or from a `belief_core_dbase` branch. Each state's sd is asserted inside its unit class's bounds, the house guard of
  `consumption.m:589-590` (FRACTION sd in (1e-4, 0.1), PERCENT in (0.05, 100)), before any bridge is applied.
- **Sample.** Every quarter with all of a row's series finite, one common window per row, to the dbase's last quarter (expected
  2026Q2 [inferred from `policy_block_report.txt:54`]).
- **Pandemic.** Primary: one dummy per quarter 2020Q1 to 2021Q4, the dd house device (`supply.m:231-234`). Arms: the reference's six
  (2020Q1 to 2021Q2); no dummies; sample ending 2019Q4.
- **Self-check SC1, the residual identity (a gate before any estimate is read; revision 1).** Revision 0's planted recovery could not
  fail: with `y* = X·b + ê` and `ê` the OLS residual, `X'ê = 0` returns `b` for ANY `X`, so a regressor without its bridge passed.
  Replacement: for each estimable row, the probe's own residual at the ported values, `e_probe = y − X·b_ported` (its regressor code:
  bridges, lags, weights), must equal an independently computed law residual `e_law` to 1e-10 at every index where both are finite:
  - **SC1-mint:** the row's law text parsed from `belief_core_eqns.inc`, `bc_*` names substituted from `belief_core_vals.inc`,
    evaluated on the mint frame. It is the check for the primary rows (IS with `phi_g` imposed).
  - **SC1-sim:** the row's literal law parsed from `belief_state_eqns.inc`, evaluated on `dbase_updated`'s `AU_BS_*` histories and the
    live `AU_PI_M`, `AU_PIBAR`, `AU_DPCOM`: the `res_bs_*` history that `calibrateresiduals` solves (`consumption.m:561`). It is the
    check for the G-OMIT arm and the simulated copy.
  - The law evaluator is a small expression parser that shares no code with the regressor builder.
  - **SC1 can fail, and the probe proves it:** SC1 runs once more with the `/100` removed from the IS row's `YHAT_US` regressor and
    must FAIL (a planted bridge error); then with `PI_GAP(-1)` replaced by `PI_GAP` (a planted lag error); each must fail, or the probe stops.
  - A row whose `e_law` is identically zero on its window is law-generated: NOT ESTIMABLE (§2).
- **Self-check SC2 (frame identity).** Each regressand is `isequaln` to the matching `AU_BS_*` series in `dbase_updated.mat`; a
  mismatch is printed with its dates and the row is not adopted.
- **Self-check SC3 (comparator, not a gate).** On the reference's window (to 2024Q4, six dummies) print the fit beside the reference's
  OLS column (`results_esat_bvar.matport.txt:10-26`), converted to model units (`beta_u_belief` ÷100 from the model column). A sign
  difference is flagged.
- **Statistics, named exactly.** `t0 = b/se` and `t_anchor = (b − b_ported)/se`, with `se` the classical OLS standard error, dof T − k,
  two-sided 5 % critical value 1.96 (the house ANCHOR TEST line, `policy_block_report.txt:54-56`). A Newey-West (4 lags) t is printed
  beside each and is not used by the rule. Also per row: T, window, R², Durbin-Watson, the intercept diagnostic.
- **Output.** `P/evidence/BV_est.txt` and `P/evidence/bv_est_A.json`, `bv_est_B.json` (name, value, se, t0, t_anchor, T, window,
  status ESTIMATED or KEPT with the reason). Values are in DD units (`belief_core_vals.inc` names).

**BV-P2 `bv_pv.m`** (companion, moments, literals; Dynare on a SCRATCH copy of `aux_consumption.mod`, the `gen_uf_pv.m` setting; nothing under `archive/` changes).

- **The override map (revision 1).** The satellite does NOT use the dd names, and one shared name carries a ×100 scale. Overrides go
  through this table only, from `bv_est_<set>.json` (dd units) to the scratch file; each satellite assignment is asserted to occur
  exactly once in CODE (comments stripped of `//` and `%` first: `aux_consumption.mod:52` contains `a1_i=0.93` inside a comment). [stated, line numbers of `archive/aux/aux_consumption.mod`]

| dd name (`belief_core_vals.inc`) | satellite name (line) | satellite value = dd value × |
|---|---|---|
| `bc_lambda_q`, `bc_sigma_q`, `bc_delta` | `lambda_q`, `sigma_q`, `delta` (:50) | 1 |
| `bc_a1_i`, `bc_a2_i` | `a1_i` (:53), `a2_i` (:53) | 1 |
| `bc_alpha_i_belief` | `alpha_i` (:52) | 1 |
| `bc_beta_u_belief` | `beta_u_belief` (:53) | **100** (satellite `u_gap` is FRACTION; 0.048 ↔ 4.80) |
| `bc_lambda_q_us_belief` | `lambda_q_us` (:54) | 1 |
| `bc_lambda_pi_belief` | `lambda_pi` (:60) | 1 |
| `bc_kappa_pi_belief` | `kappa_pi` (:61) | 1 |
| `bc_beta_pc_m_belief` | `beta_pc_m` (:63) | 1 |
| `bc_gamma_oil_belief` | `gamma_oil` (:57) | 1 (satellite `dln_pcom` is percent; dd writes `100*AU_DPCOM`) |
| `bc_rho_u_gap` | `rho_u_gap` (:64) | 1 |
| `bc_okun_map` | `okun_coeff` (:65) | 1/100 |
| `bc_rho_qm_belief`, `bc_psi_qm_wd_belief`, `bc_psi_qm` | `rho_qm`, `psi_qm_wd`, `psi_qm` (:128) | 1 |
| `bc_rho_nmk`, `bc_beta_nmk_xed`, `bc_beta_nmk_c`, `bc_rho_dw` | same names (:128) | 1 |
| `bc_w_qn_nm` + `bc_w_qn_ag` | `w_qn_nm` (:128) | the sum (0.583 + 0.0213 = 0.6043) |
| `bc_rho_g_belief`, `bc_phi_g_belief` | same names (:133) | 1 (never overridden: §2) |
| `bc_rho_s_belief`, `bc_b_pm_s_belief` | same names (:138, :139) | 1 |
| `bc_rho_pm`, `bc_rho_pcom` | `rho_pm`, `rho_pcom` (:101) | 1 |

  Not in the map and never overridden: `alpha_pc` (:62, −0.0002; dropped in dd), `rho_piQ`, the US block, `lambda_pibar`, the PAYG,
  wage and income laws.
- **Controls at the ported values, each an assert:** `AU_PV_I_UIP` and `AU_PV_PID` reproduced to 1e-9 (`gen_uf_pv.m:34-41`); the twelve
  typed `uf_t` loadings to 5e-13; the thirteen terms of `AU_PV_I` as the joint carries them (`.mod:2873`) to 5e-13.
- **Companion control (revision 1; can fail on a name or scale error).** For the ported set AND for each set about to be adopted:
  bv_pv.m assembles the dd fifteen-state reduced-form companion itself from the regenerated `belief_core_vals.inc` (`A0^{-1}A1`, the
  contemporaneous Okun and policy legs solved), and asserts that the scratch satellite's companion (`get_companion_matrix`) on the
  fifteen shared states, transformed to dd units (`D·Φ_sat·D^{-1}`, `D` = 100 on `u_gap`, `yhat_us`, `s_gap`, `s_gap_lag`, 1 elsewhere),
  equals it to 1e-12 in every cell but one: the documented `alpha_pc` cell, where `Φ_sat[pi, pibar] − Φ_dd[pi, pibar]` must equal
  `−alpha_pc` = +0.0002 to 1e-12 (`belief_core_eqns.inc` comment on the missing piQ leg). The satellite's columns on non-shared states in
  shared rows must be zero except `Φ_sat[pi, piQ]` = `alpha_pc`.
- **Planted scale control (revision 1).** `beta_u_belief` alone overridden to twice its dd value (0.096, i.e. 9.60 in the satellite):
  the change in `AU_PV_I`'s `AU_BS_U_GAP` loading computed from the satellite must agree, within 1 % of the change, with the same change
  computed on the dd companion by `w·e_i'(I − βΦ_dd)^{-1}Φ_dd`; the satellite-only states' contribution is printed as the residual. A
  ×100 error gives a 99 % disagreement.
- **Then for the ported set, A and B:** all eigenvalues and the spectral radius; the reference's three retention filters (reported);
  the unconditional variance (Lyapunov, innovation covariance from BV-P1's residuals) beside each state's data sd; the sustained response
  `(I − Φ)^{-1}` to the rate and exchange-rate innovations; the discounted sums at 0.92, 0.95, 0.97, 0.98; the four re-derived literals in
  their stored timing; the ROW UIP constant re-derived; **K-RKBB**: `w`, the ROW 2.2 and MC5 reduced forms, and pass/fail against
  [0.1521, 0.2371].
- **Output.** `P/evidence/BV_companion.txt`, `P/evidence/BV_literals_<set>.json` (the four literal vectors, the ROW UIP constant, `w`,
  the US root).

## 5 Predictions

**Reach.** [stated from §1.2] In R0 and HY every class arm is reached: the minted `h` multiply live states that move on every shock.
In MCE the core is reached only through `AU_PV_I` (the 10-year rate), plus anything the hosts re-estimate on the new companions
[inferred; R7 settles it]. Arms: `eps_c`, `eps_s`, `eps_pibar_au`, `eps_ustar` A/B, `eps_pop_bar` A/B, `eps_wdr`, `eps_i`, `eps_g`,
`eps_tot_perm`, `eps_tp`, `eps_pQ_nm`, `eps_eff_bar` (`class_table_report.txt`). No class arm moves `AU_BS_YHAT_US` or `AU_BS_G_GAP`
(`apply_review_rows.m:746`; `belief_partner.m:14-15`), so the US root and the fiscal legs act only through minted loadings on live states.

Record cells [stated, `class_table_report.txt`, eps_i]: GDP −0.3365 / −0.3326 (R0 / MCE), consumption −0.3030 / −0.3163, business
investment −1.3773 / −1.1622, dwellings −0.9293 / −0.8889, unemployment +0.1192 / +0.2049, CPI −0.1280 / −0.1929, real exchange rate
−0.8699 / −0.8737, 10-year +0.2296 / +0.2040 at Q1.

| what | regime | prediction | band |
|---|---|---|---|
| Null patch against the record | R0, MCE | no cell moves | 0.005 (the known Tier D null inexactness) |
| `eps_i` 10-year at Q1 | R0 | equals `0.03 + 0.97·h_i`, `h_i` the new `AU_PV_I` loading on `AU_I_GAP` (0.206162 today gives 0.2300 against 0.2296 measured) | ±0.002 |
| `eps_i` real exchange rate peak | R0 | scales with the new `AU_PV_FRB` loading on `AU_I_GAP` over 6.2403 | ±15 % of that ratio |
| `eps_i` GDP, consumption, investment, unemployment, CPI | R0, HY | signs kept; peak sizes move | within ±25 % of the record |
| every arm, every cell not driven by the 10-year rate | MCE | unchanged | ±5 % of the record peak |
| `eps_s` (partner fires `res_bs_s_gap`) | R0 | moves only if `rho_s_belief` is adopted away from 0.775; then the import-price and CPI cells move with it | ±15 % |
| `eps_tot_perm`, `eps_pQ_nm`, `eps_pibar_au` | R0, HY | reached through `AU_DPCOM`, `AU_PI_M`, `AU_PIBAR` into `AU_BS_PI_GAP` and the expected-inflation legs | ±25 % |
| `eps_c`, `eps_g`, `eps_ustar`, `eps_pop_bar`, `eps_wdr`, `eps_tp`, `eps_eff_bar` | R0, HY | reached through minted `h` only | ±15 % |
| HY no-shock reference and every standard shock | HY | converge (R7b) | wall |
| permanent arms, long run (eighteen R0 arms at Q200, Q400) | R0 | no long-run level changes: the core is stationary and enters gaps only | no new FAIL, no new drift |
| the zero set of minted loadings (`minted_loadings_pin.txt`) | — | unchanged: the restrictions are the same | exact |
| gap-component constants | — | MOVE, and satisfy `h_constant + 0.625·(h_AU_PIBAR + h_AU_PI_M) = 0` | 1e-12 |

- **Direction is not signed for the ±25 % rows.** Each cell is the net of several re-minted loadings; one equation does not sign it.
- **A prior on which rows will change** [inferred from the REFERENCE frame's OLS column, `results_esat_bvar.matport.txt:10-26`; the dd
  frame may differ]: US root toward 0.96 (t against 0.8954 about +2.4); `beta_u_belief` toward 0.087 (about +1.9); `okun_coeff`
  toward −0.084 (about +1.2); `kappa_pi` toward 14 on the aggregate gap (about +1.3); `sigma_q`, `delta`, `psi_qm_wd`, `gamma_oil`,
  `beta_pc_m`, `alpha_i` insignificant against zero, so kept. A US root near 0.96 sits close to the reference's 0.99 retention filter
  (§7: reported, not an automatic drop).
- A cell that leaves its comparison range is re-verified and disclosed, not tuned back.

## 6 Controls

- **Null (generator).** An empty estimate overlay regenerates the five `.inc` files byte-identical to the record (`cmp`). In R1.
- **Null (Tier D patch writer), revision 1: in R1, no MATLAB.** `bv_null_patch.py` rewrites the twelve `AU_BS_*` lines and the four
  literals with their own values on a copy of the joint; `cmp` against the live joint must report identity. (Revision 0 spent a 4-minute
  DEV_MCE run on this; with a byte-identical joint that run compares the record panel with itself.)
- **Planted (estimator), revision 1.** SC1's planted bridge and lag errors must fail (§4).
- **Planted (satellite).** The companion control and the planted `beta_u_belief` scale control (§4, BV-P2).
- **Planted (model).** `a1_i` set to 0.85 in the scratch companion, `AU_PV_I` re-derived by `bv_pv.m`, patched into the joint with the
  `AU_BS_I_GAP` literal: the `eps_i` 10-year response at Q1 in R0 must equal `0.03 + 0.97·h_i(0.85)` within ±0.002 and FALL from the record.
- **MCE patch hygiene.** With `DEV_MCE=1` and `DEV_PATCH`, the record panel's log must show zero edited lines (`run_dev.sh:31-33`).
- **Insulation.** The regenerated `belief_core_eqns.inc` and `belief_state_eqns.inc`, with numeric literals masked, are identical to
  the record's; `belief_partner.m` is untouched.
- **Literal-site ownership (revision 1).** R1 extracts every twelve-decimal number of the four PV lines of the joint and greps
  `auspac/blocks/*.m`, `auspac/blocks/*.mod`, `auspac/model/*.m`; every hit must be a site an apply script owns (§10) or on the false-hit
  list of §1.1; any other hit fails R1. The two probes of §1.1 are listed as stale-after-adoption and left for the landing tail.

## 7 Kill clauses

DESIGN.md's adoption rule, items 1 to 6, binds as written. This row adds:

- **Per coefficient (R89):** significant against zero (|t0| ≥ 1.96) → the estimate is taken, whatever its t against the anchor;
  insignificant → the ported value is kept, disclosed as calibrated, and the row is re-fitted with it imposed so the other
  coefficients are conditional on it. A wrong-signed significant estimate is never overridden: it goes FOR THE PRINCIPAL.
- **Per equation:** a row is adopted whole. A row with a law-generated regressand, or one that fails SC1 or SC2, is not adopted.
- **As a system (revision 1).** The only automatic wall is a correctness condition: the adopted companion's spectral radius is below 1
  (a stationary belief VAR). The reference's three retention filters (spectral radius below 0.99, `kappa_pi ≥ 0`, a monotone believed-
  rate response) are draw-retention devices of its Gibbs sampler (`estimate_esat_bvar.m:16`), not rulings. A companion that fails one
  is REPORTED with the row responsible (the row whose adoption moves the failing statistic most) and goes FOR THE PRINCIPAL; no row is
  dropped automatically. R89: "a significant estimate is never overridden" (§1.-579, `:3363`).
- **K-PV:** any `bv_pv.m` control at the ported values fails, or the companion control or the planted scale control fails → no literal
  is re-derived; stop.
- **K-ZERO:** the set of exactly-zero minted loadings changes → stop (a restriction moved, or a channel went weightless: Check J's class).
- **K-INS:** the insulation control of §6 fails → stop. The closed item is not reopened by this row.
- **K-GN (revision 1, replaces revision 0's "every constant unchanged", which would have stopped every set for a benign reason).** In the
  workspace joint: (a) every `pac_*_growth_neutrality_correction` scalar and every `kappa_*_gn` term equals the record's to 1e-12, or the
  change is traced to a host re-estimate and reported; (b) for every gap component, `h_constant + bc_pi_ss_au·(h_AU_PIBAR + h_AU_PI_M)
  = 0` to 1e-12 (the companion's mean is still zero); (c) the trending components' constants and the mining constant are reported, with
  ROW MC14's own assert (`apply_review_rows.m:993`) and ROW MC15's as the walls (a pilot abort there is a stop). (a) or (b) failing → stop.
- **K-RKBB (revision 1; PROVISIONAL DECISION 2026-12-03 supersedes the 'outside → not taken' branch, §11).** Inside [0.1521, 0.2371]:
  PASS, 0.0442 kept. Outside: REDERIVE -- `business_inv.m:56`'s literal and `rkbb_ship` are re-derived from the new companion
  (au_rkb_i10y·(0.25 + 0.75·w), 4 decimals) by the apply scripts and the set IS taken to R7/R8; FAIL only if that literal misses a 10 % wall.
  [superseded, revision 1:] The new `AU_PV_I` weight `w` on `AU_I_GAP(-1)` lies in [0.1521, 0.2371] (the two pilot walls
  `apply_review_rows.m:176`, `:958`), printed by bv_pv.m for each set BEFORE its pilot. Outside → that set is not taken to R7/R8; the
  remedy (re-deriving `business_inv.m:56`'s 0.0442 and `rkbb_ship`, which re-mints business investment) is a separate change, FOR THE
  PRINCIPAL. Setting `AUSPAC_RKBB` to pass the walls is not allowed: it switches both walls off.
- **K-LIT:** a typed literal, a hard-coded root or an asserted literal string that depends on a changed law did not change in R7's
  parameter and text diff → stop. Exempt, by the house tolerance: the 0.0442 inside K-RKBB's window.
- **K-LAUNCH:** the R0 no-shock path fails to converge or W1 is FALSE. The launch path will change (the `res_bs_*` histories and the
  decay of the belief states from launch do); its change is reported, and forecast skill is not a criterion.
- **K-HY (revision 1):** in R7b the HY no-shock reference does not converge, a standard shock does not solve (check_three_regime D1), or
  a sign leg of adoption-rule item 5 fails in any regime → the set is not adopted.
- **Set order:** A first. If A fails any clause other than K-PV or K-INS, B is read once. If B fails, NOT ADOPTED, with the failing line.

## 8 Rulings touched

- **The insulated belief VAR (closed list, CLAUDE.md; register §5, `:14662-14664`):** "The insulated-companion *design* is closed; the
  implied *magnitudes* have never been bounded — diagnostic only ... explicitly **not** an invitation to reopen the belief VAR,
  `sigma_q` or `kappa_w`." Test carried: K-INS (what each law reads, its shocks and the partner table are unchanged). `sigma_q` stays imposed unless significant.
- **§4 item 4.9 (`:13777-13803`), ADJACENT, NOT DISCHARGED (revision 1).** 4.9 gates on estimating a DIFF-FORM (dd member) belief law and
  rebuilding the reference's aux mints with it; its step (3) reopens the closed ruling when "companion membership changes". This row
  re-estimates the existing GAP laws' coefficients and changes no membership, so it does not deliver 4.9's gate; the framing in
  DESIGN.md's rows table ("the estimation gate of the parked item §4 4.9") is too strong and is corrected here. 4.9's rider ("kappa_w/
  sigma_q re-pin to the NEW companion's sustained moments") has no dd counterpart that I could find: no `kappa_w` or `sigma_q` name
  exists in the dd model (model_facts `--like`: only `au_kappa_wG_stab`, not belief-pinned); the two `_norm` parameters
  (`au_pcom_norm`, `au_pcom_aud_norm`) are history normalisations (`financial.m:748`, `:936`); the dd code's "pinning doctrine" sites
  (`pf_own_rate.m:13`, `pf_termpe.m:79`, `apply_review_rows.m:965`) pin to the model's own no-shock moments, not to the belief
  companion [stated, grep of `auspac/blocks`, `auspac/model`, `auspac/aux`]. `bv_param_diff.py` lists any parameter that moves in R7 so
  a pinned constant I missed would surface there.
- **R89 (§1.-579, `:3363`):** "Speeds, lags and belief companions are re-estimated block by block ... an insignificant estimate keeps
  the imposed family value (IG7e's rule, disclosed); a significant estimate is never overridden." Test: the per-coefficient rule of §7,
  and no automatic drop at the system level.
- **CLAUDE.md hard rule:** "Never impose a stylised fact against a significant estimate". Test: the 0.99 and monotone filters report, they do not drop.
- **R272 (§1.-900):** "keep all history as actual data ... not proxies." Test: SC2, and no law-generated regressand.
- **R351 / R352 (§1.-1042 / -1043):** "each belief state = the data history of the gap it is a belief about, the lags exact,
  AU_BS_G_GAP left zero (the AU_G_GAP frozen-state verdict is not reopened)". Test: the fiscal coefficients are kept ported (§2); histories unchanged.
- **The `AU_G_GAP` frozen-state verdict (`frozen_states_pin.txt:34`, M5/CLOSED):** reopening it "needs a RULING ABOUT PRODUCTION". Test:
  `phi_g`, `rho_g` not adopted; the G-FREE arm is a read.
- **R132 (§1.-669) and row B1b (§1.-391):** "partnered beliefs are the scenario default". Test: `belief_partner.m` unchanged.
- **Row RV104 (§1.-1236; `uf_belief_rows_pin.txt:1-3`):** "if a belief law changes, RE-MINT the loadings with gen_uf_pv.m and re-cut
  this pin." Test: K-LIT, and the pin's ten lines equal the new joint's.
- **Rows 2.2 and MC5 (`apply_review_rows.m:171-176`, `:948-959`):** the 0.0442 literal checked within 10 %. Test: K-RKBB.
- **Pinning doctrine (CLAUDE.md):** normalisation constants pin to the belief companion's own sustained and long-run moments. Test: `BV_companion.txt` reports those moments for the adopted companion, and nothing is pinned to a live-simulation moment.
- **Not read in the register, cited from code only:** the prior-width rulings (§1.-33, `estimate_esat_bvar.m:91-105`) and the `a1_i` re-adjudication (§1.-57 / -59, `au_pac.mod:1121-1130`). The verifier should read both entries.

## 9 Run list

| id | kind | min | what it settles |
|---|---|---|---|
| R1 `BV_static` | PROBE | 1 | No MATLAB. Every apply script's anchors occur exactly once in the live tree (dry run); every satellite override assignment once in code; the generator's null overlay byte-identical (`cmp`); the null patch writer's joint byte-identical (`cmp`); the literal-site ownership sweep (§6). |
| R2 `BV_est` | PROBE | 3 | BV-P1: provenance and unit-class bounds, SC1 (with its planted failures), SC2, SC3, every coefficient with t0 and t_anchor, the IS arms G-FREE and G-OMIT, sets A and B. |
| R3 `BV_pv` | PROBE | 5 | BV-P2: literal controls, the companion control, the planted scale control, eigenvalues, filters (reported), moments, the re-derived literals and ROW UIP constant for A and B and for the planted 0.85, K-RKBB per set. |
| R4 `NULL_BV` | TIER_D_MCE | 4 | CONDITIONAL: only if `~/AUSPAC_devws/devcache/record_<record hash>_R200_M100_R0MCE_all.csv` is absent at queue time (it fills the record panel cache). Present for b7e77fdc54fb on 2026-12-03 [stated, ls], so skipped unless the record moves. |
| R5 `BV_plant` | TIER_D | 2.5 | The planted `a1_i` 0.85 control: 10-year at Q1 against its closed form. |
| R6 `BV_A_lit` | TIER_D_MCE | 4 | Set A's belief laws and literals with the OLD minted `h`: the literal channel alone in R0; in MCE the whole effect short of host re-estimation. |
| R7 `BV_A_ws` | WORKSPACE_PILOT | 30 | Set A in `~/AUSPAC_devws` (only if K-RKBB passed in R3): pilot gate; parameter and text diff against the record (K-GN, K-LIT, K-ZERO); R0 + MCE panel; W1, W2, W3e; the eighteen R0 long-run arms and the Q400 read in R0. |
| R7b `BV_A_hy` | WORKSPACE_PILOT | 20 | Same workspace, after R7 passes: `run_unconditional.sh 200` and Check RC (adoption item 2); `run_class_table_probe.m` in all three regimes (≈ 6–10 min); `check_three_regime.py` D1 and the HY no-shock reference (adoption item 3 for HY); the `eps_i` sign legs in R0, MCE and HY (item 5); `class_table_diff3.py` against the record. |
| R8 `BV_B_ws` | WORKSPACE_PILOT | 30 | Set B, only if A fails a clause (and B passes K-RKBB). |
| R8b `BV_B_hy` | WORKSPACE_PILOT | 20 | R7b for set B, only if R8 passes. |

Revision 0 deferred HY to the landing's light battery; that would have let adoption items 3 and 5 pass vacuously for the one forward
regime that uses the re-minted loadings. With R7b, the WF-2 verdict covers all three regimes. `au_sp_rho` is re-estimated on the
premium's history only by the pilot (`apply_review_rows.m:1250`), so R6 runs on a stale value: disclosed, R7 settles it.
Total if A passes: about 70 MATLAB minutes (R2 3, R3 5, R5 2.5, R6 4, R7 30, R7b 20, plus R4's 4 only if the cache is gone).

## 10 Files the coder must produce (all under `P/`)

| file | purpose | anchors asserted exactly once |
|---|---|---|
| `probes/bv_est.m` | BV-P1 | reads `belief_core_vals.inc` by the `local_pcore` pattern; no typed coefficient; its law-text parser is separate code from its regressor builder |
| `probes/bv_pv.m` | BV-P2, parameterised by an override JSON in dd units | each satellite assignment of the §4 map, in code with comments stripped; the map's scales |
| `tools/bv_static.py` | R1 | runs every apply script with `--check`; the two `cmp` nulls; the literal-site ownership sweep |
| `patches/bv_null_patch.py`, `bv_lit_patch.py`, `bv_planted_patch.py` | Tier D | the twelve `\tAU_BS_* =  ` lines; `\tAU_PV_I =  0.03*AU_I_GAP+0.97*(`; `\tAU_PV_I_UIP =  (-0.080000000000)*`; `\tAU_PV_PID =  0.071562680483*`; `\tAU_PV_FRB =  2.094509348596*` |
| `apply/apply_bv_generator.py` | `make_belief_core.py` reads `auspac/blocks/belief_core_est.json` after the compiled values; refuses a name outside the estimable list; derives `okun_map`; prints PORTED or ESTIMATED per value; rewrites the banner | `    par = {p['name']: p['value'] for p in d['param']}` (count 1 [stated]) |
| `apply/apply_bv_blocks.py` | the five `bc_ok` asserts and `belmap` compare against the generator's adopted table, not `pprod`; the two literal tables and their C7 anchors; **C5 re-pointed** (revision 1): `financial.m:375-386` asserts `r31_coef` against `auspac/blocks/belief_literals.json` (written by this script from `BV_literals_<set>.json`) to 1e-12, and keeps the `archive/au_pac.mod` parse as a PRINTED comparator (worst difference printed, no assert); the report `fprintf`s at `financial.m:1409`, `:1721` print `r31_coef(8)` | `bc_ok = abs(pval('bc_a1_i') - pprod('a1_i')) < 1e-12 ...` in `consumption.m`, `dwelling.m`, `business_inv.m`, `employment.m`, `prices.m`; `belmap = {'lambda_q','bc_lambda_q';`; `r31_coef   = [ +0.184840183326;`; `r32_coef   = [ +0.253693928187;`; `'AU_PV_I = +0.184840183326'`; `'AU_PV_I_UIP = -0.080000000000'`; `financial.mod` `AU_PV_I = +0.184840183326*` and `AU_PV_I_UIP = -0.080000000000*`; `assert(r31_c5worst < 1e-12, 'financial ROW 3.1 (C5): the 14 coefficients differ from au_pac.mod''s pv_i literal` |
| `apply/apply_bv_review_rows.py` | `uf_t`, `eu_pid` AND `eu_c` re-typed from `BV_literals_<set>.json` (`eu_c` asserted equal to `eu_pid`'s coefficients with the same bridges); the US root read from the joint; the ROW UIP constant re-derived; the two literal-string asserts re-typed from the JSON; the pin re-cut | `    'AU_BS_G_GAP', 'lev', 2.094509348596; ...`; `eu_pid = [sprintf('\tAU_PV_PID =  0.071562680483*`; `    eu_c = [0.071562680483, ` (`:1195`); `'+0.206162049959*AU_I_GAP(-1)'` (`:952`); `'AU_BS_YHAT_US(-1)/100*0.042706705601'` (`:420`); `+0.193823687246/100` (`:425`); the twelve `0.8954` sites, each by its full line. NOT edited: `rkbb_ship = 0.0442;` (`:171`) and `business_inv.m:56` (K-RKBB) |
| `tools/bv_ws.sh` | R7 / R8 on the `rv_post.sh` P2 pattern, plus the long-run arms; R7b / R8b in the same workspace | stops on `PILOT: ABORTED`, on a missing `PILOT GATE: ALL PASS`, on a running MATLAB, on `CHECK RC` not PASS, on a class table that did not rewrite its report |
| `tools/bv_param_diff.py` | every parameter and every typed literal of the joint, record against workspace; lists what changed and what a changed law feeds that did NOT change; evaluates K-GN (a) and (b) | — |

Landing-tail items the coder lists but does not build: Check B's pin and verdicts (it scores the minted `h` against the reference's
frozen literals, so every ratio moves on adoption and its status needs a ruling), `nc_m3c_control.py`, `nc_m4b_control.py`, the
provenance rows for the `bc_*` values, the two probes with typed literals (`m1_prestage_probe.m`, `rkb_channel_probe.m`), the comment at
`financial.m:195`, the disclosures.

## 11 Verifier findings not accepted

None rejected. All seven findings were checked against the source and hold. Where the revision departs from the verifier's proposed fix,
the reason is here:

- **Finding 1.** Accepted, and wider than stated: the sweep also found `apply_review_rows.m:176` (ROW 2.2's wall on the same weight),
  `:425` (the ROW UIP constant 0.193823687246, companion-derived) and `:1195` (`eu_c`, an unasserted second copy of the `AU_PV_PID`
  coefficients). Minor: `:421`'s AR(0.8954) assert is one of the twelve 0.8954 sites, so the twelve did cover that one; `:420`, `:952`
  and C5 were not covered.
- **Finding 2.** Accepted. The planted `beta_u_belief` check is stated as an agreement test (satellite against the dd companion, within 1 %
  of the change) rather than an exact closed form, because the satellite's extra states (piQ through `alpha_pc`) add a small term the dd
  companion lacks; it still separates ×1 from ×100. The Phi control carries the one documented `alpha_pc` cell as an exact exception.
- **Finding 4.** Accepted. The unit-class bounds are at `consumption.m:589-590` (the verifier cited 590-591).
- **Finding 6.** Accepted on the facts. Of its two fixes I took the second (keep the omission's consequence visible: arms G-FREE and
  G-OMIT) with a refinement: the primary IS row imposes `phi_g` at its ported value on the mint frame rather than omitting it, since the
  mint law reads `AU_G_GAP` there; `phi_g` and `rho_g` stay ported under the `AU_G_GAP` frozen-state verdict (`frozen_states_pin.txt:34`),
  which is a unit-class question about the reference that this row cannot settle.
- **Finding 8.** Accepted in full; R4 is kept only as a conditional cache-filler.

### 11.1 Fixer (2026-12-03): spec corrections and the provisional decisions built in

The build read (evidence/wf1_result.json, rows[key=BV].build_findings) returned STOP with eight findings. All eight were confirmed and fixed in
`build/BV/` (RUNLIST.md, "Fixer's changes"). Two touch this spec:

- **§2, the circularity sentence was wrong.** SC1 sees a self-generated history only when the construction is the law itself; the
  AU_YHAT_DW_GAP branch's residual is (1-rho_dw)·d(t-1). Corrected in §2. The guard is by provenance in BV-P1 (`CIRCULAR`). It is dead
  today, because dbase.mat ships both constructed series.
- **§7 K-GN (a) needed no correction.** The tool was stricter than the spec, and it now implements the spec: the trace is mechanical (a
  parameter of the host equation moved). It rests on Dynare's growth-neutrality correction depending only on the host's ECM/AR polynomial and
  beta (`pac-tools/hVectors.m:70`, `+pac/+update/parameters.m:256-317`), never on the auxiliary companion.

The main session's PROVISIONAL DECISIONS (2026-12-03, the principal's instruction "land under provisional rulings") are built in:

- **K-RKBB:** outside the window the literal is RE-DERIVED, not the set dropped (§7 amended above). It is disclosed at landing, with the old
  question kept for the principal: whether re-deriving it (which re-mints business investment) is acceptable as a consequence of this row.
- **G-FREE:** a significant phi_g goes FOR THE PRINCIPAL; the primary keeps phi_g and rho_g ported. This was already the design (§2, §4).
- **System filters:** spectral radius < 1 is the only automatic wall (`SPECTRAL WALL`). A 0.99 or monotone miss is reported with each adopted row's
  reversion effect and the responsible row. This was already §7's text; the responsible-row computation is now built (bv_pv.m `local_resp`).
- **Check B:** after adoption it is re-pinned against the new mint (`tools/bv_checkb_repin.py --write`, landing tail). It is a self-consistency
  pin, disclosed in the pin file. §10's "status needs a ruling" is answered provisionally. On the record the checker already measures above
  its pin on 3 of 6 rows (ih, c, n_nm), and the dry run labels that pre-existing slack separately from the adoption's moves.

## What I could not determine

- The dbase's sample and which core histories are data and which are law-generated in the core's frame (no MATLAB; BV-P1 prints it
  first, and SC1 detects a law-generated row).
- Whether the sweep of §1.1 is complete outside the searched folders. `bv_param_diff.py` exists to find the rest; `host_roots_pin.txt`
  and `kappa_live_pin.txt` were not read.
- Whether any host coefficient is re-estimated on the companion in the pilot (it decides whether R6's MCE read is complete).
- Whether the four literals' timing in the joint (row MC5 moved `AU_PV_I` to this quarter's states) is reproduced by one formula; the 5e-13 control in BV-P2 decides it.
- The dd-frame estimates themselves: every numeric direction in §5 beyond the identity-level rows rests on the reference frame's OLS column.
- Whether `run_unconditional.sh` and Check RC run unchanged in `~/AUSPAC_devws` (the D12 pattern ran the pilot, the panel and the PF
  gates there, not the recalibration) [inferred that they do, since `auspac_env.sh` resolves the root from the workspace].
