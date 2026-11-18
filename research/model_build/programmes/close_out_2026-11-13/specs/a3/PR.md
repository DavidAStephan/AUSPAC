# Programme A3, group PR: the market price target's capital term, its cyclical add-on, GST pass-through and the import deflator's long run (audit 3, finding 6, the price part of finding 12, A2 F3 and F7)

<!-- model-sha1: 124cabfbb2df2dee114436db1dadc4d7e4f70f5f | repo-head: 609bb05 | flags:  | written: 2026-11-17 -->

Design agent, 2026-11-17, read-only on the model (no MATLAB, no Dynare). Basis: the live joint `auspac/model/consumption_joint.mod`
(124cabfbb2df, `model_facts --check` FRESH); line numbers are the joint's. Tags: [stated] = read in code, a report or a PDF text; [inferred] =
my reading or arithmetic; [preview] = a Python computation on `auspac/data/dbase_updated.mat` mirroring the MATLAB data drafts
(`/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/6dbfea0c-982e-4158-bed0-6b56dea61167/scratchpad/a3_PR/preview.py`, output
`preview_out.txt` beside it; its record-form controls reproduce the joint's coefficients to 1e-10). A preview is NOT the block's estimate and
NOT a model run. The long-run predictions in F6.5 are first-order arithmetic on the record's LR report (`lr_pred.txt` in the same folder).
Nothing here was simulated.

Deliverables (`research/model_build/programmes/close_out_2026-11-13/tools/a3/`): `dev_patch_pr_kdeep.py` (F6), `dev_patch_pr_gst.py` (F12),
data drafts `pr_import_deflator_t0.m` (F7) and `pr_gst_t0.m` (F12). F3 needs no patch (DEV_SET only). The patches import INV's helper
`inv_common.py` read-only.

## F6. The price target's capital-deepening term: whole-economy capital at coefficient 1

**1. Finding, equations [stated].**
- Target (L2758, name `AU_PQ_O`): `AU_PQ_O = res_AU_PQ_O + log(AU_W) + au_pq_c0 - AU_PROD_LAB - au_kd_on*AU_KDEEP(-1)`; block source
  `auspac/blocks/prices.mod:1146` (without the KD term), the KD term added by `auspac/model/apply_review_rows.m:251-257` (ROW KD).
- `AU_KDEEP = AU_YSTAR_L - AU_ELS_L - X_AU_KDREF` (L2761). `AU_YSTAR_L = AU_ELS_L + au_ces_gamma_l + sigma/(sigma-1)*log(alpha*exp(rho*(log(AU_K)
  - AU_ELS_L)) + 1 - alpha)` (L3258), `AU_K = AU_KB + AU_KH` (L3249), `AU_KB = AU_KB_NM + exp(AU_KM_L) + AU_KB_AG` (L3243).
- Market potential (L3288): `AU_QN_NM_L = ELS' + au_ces_gamma_l + sigma/(sigma-1)*log(1-alpha+alpha*exp(rho*(log(AU_KB_NM) - ELS' - au_ces_kl0_nm)))
  + au_kappa_xq*(AU_WDR_DD*(1-chi) + AU_WDR_CAP*chi)`, ELS' = `AU_ELS_L + au_gm_on*(AU_NSTAR_MKT_L(-1) - AU_NSTAR_L(-1) - X_AU_NMSREF)`.
- Values (model_facts): au_kd_on 1 (ROW KD gate), au_ces_sigma 0.5366, au_ces_alpha 0.35, au_ces_kl0_nm -0.85061, au_gm_on 1, au_kappa_xq 0.24,
  au_chi_wdrcap 1; host (L2755) au_ecm_pac_pq 0.05 (CALIBRATED, R425), au_pq_pac_L1 0.5847 (estimated), au_pq_ygap_sr 0.1544, au_pq_rer 0.0013.
- The wage law (L2965) has no level correction (au_ecm_pac_w 0, au_w_rw_gap 0; disclosure 60) and `AU_RW_L = AU_PQ_O - log(AU_PQ_NM)` (L2968)
  has no live reader (au_n_rw 0, R434): the real wage is set by the price target, `log W - log PQ_NM = AU_PROD_LAB + AU_KDEEP(-1) - c0 + AU_RW_L`.
- **Identity [stated, L3255/L3261/L3264]:** `AU_ELS_L - AU_NSTAR_L = AU_PROD_LAB`, so `AU_PROD_LAB + AU_KDEEP = AU_PROD_TR - X_AU_KDREF`: the target
  is the wage over TREND AVERAGE labour productivity of the whole economy, Y*/N*. That is the Cobb-Douglas frontier (constant labour share).
- Capital at 2026Q2 (dbase) [stated]: AU_KB_NM 44.3 %, AU_KH 39.2 %, mining 14.2 %, farm 2.3 % of AU_K. Capital shares in the two CES terms:
  whole economy s_K^W = 0.361 at launch (0.339-0.373 over 1995-2026), market s_K^M = 0.3535 [preview; the patch prints 0.35349].
- Sensitivities of the target [inferred, first order]: +1 % of AU_KH lowers it 0.392 x 0.361 = **0.141 %** on the record; +1 % mining capital
  0.051 %; +1 % AU_KB_NM 0.160 % (record), 0.354 % (market capital at 1), **0.659 %** (market capital at 1/sigma).

**2. The algebra, checked [inferred, derived here from the model's own CES].** Write the market technology as the supply block does:
Q = Gamma*E'*[(1-alpha) + alpha*(K/(E'*k0))^rho]^(1/rho), rho = (sigma-1)/sigma, E' = A*N (A = efficiency x hours per head = exp(AU_PROD_LAB)).
- MPL per efficiency unit: dQ/dE' = (1-alpha)*Gamma^rho*(Q/E')^(1/sigma); per worker: dQ/dN = A*dQ/dE'.
- Price FOC with markup mu: P = mu*W/(dQ/dN), so **p* = c0 + w - a - (1/sigma)*(q - e')**, c0 = log mu - log(1-alpha) - rho*gamma.
  (q - e') = gamma + CES(k - e'), so with `AU_PROD_LAB` (= a) already in the target at 1, the coefficient on the CES term is **1/sigma = 1.8636**
  (on k - e' it is s_K/sigma = 0.659). The record's coefficient 1 is the sigma = 1 case. With sigma 0.5366 < 1 the labour share
  (1-alpha)Gamma^rho*(Q/E')^((1-sigma)/sigma)/mu RISES with capital deepening, so the price must fall by more than average productivity rises.
  This reproduces A2's `w - e - (1/sigma)(q - e - n)` (its e = log A, its n = log N). It is the labour FOC that WP0 verified to 2e-11 and that
  §1.-1151's SCOPE wrote: `- 1/(sigma-1)*log[(1-alpha) + alpha*exp(rho*(log AU_KB_NM(-1) - AU_ELS_L(-1) - kl0))]` = -(1/sigma)*CES [stated, SCOPE.md:22-23].
- FR-BDF writes the same frontier in the trend marginal return of capital (eq 38) instead of K/E'; the two are equivalent on the CES [inferred].
- The world-demand add-on is not a factor input. If it were read as Hicks-neutral TFP its coefficient would be 1, not 1/sigma
  (rho + 1/sigma = 1). It is excluded because the LR walls require real_wage = 1 on eps_eff_wdr: at 1 it would add about +0.24 % [inferred].

**3. History [stated].**
- **R421-R423 (§1.-1151..-1153):** the target was SCOPED and RULED (R423) as the markup over trend ULC **with** the K/E term on MARKET capital
  through the market CES, i.e. this spec's `mktdual` in levels. WP1: price and target not cointegrated (ADF -2.48), pure markup -2.88.
- **R424 (§1.-1154, the principal "(a)"):** the K/E term was DROPPED. WP2 Tier D V1/V2 (the K/E target) made the MCE setup REFUSE (pf_termpe:
  target drift unsettled, 0.34 -> 0.56 %/q), with a level mismatch against AU_RW_L. Stated reason: "on a balanced growth path equal".
  Landed as WP3 (disclosure 60).
- **ROW KD (dynamics review finding L7 / row 3.7; §1.-1173, R435; disclosure 72 (e); `apply_review_rows.m:245-257, :462-465`;
  `auspac_baseline.m:1093, :1142-1145`).** L7: "on the commodity arm capital rises 0.91 % and potential 0.32 % while the target real wage does
  not move and the labour share falls" (REVIEW_AND_FIX_PLAN.md:117). KD BUILT `-au_kd_on*AU_KDEEP(-1)` with AU_KDEEP = AU_YSTAR_L - AU_ELS_L
  ("the CES term", source comment), in GAP FORM. X_AU_KDREF is the realised series on history, so AU_KDEEP is zero there and no estimate
  moved. On the projection it is the all-terms-off no-shock path (au_kd_on = 0 on the reference pass). That removes R424's objection [superseded] (a design-time test setting, not the model's value)
  (the term is zero on the no-shock path).
  TESTED: only the light battery NTL2 (converges in R0/MCE/HY; scoreboard NO KILL; no PF walls, no full LR probe). No KD-specific Tier D,
  Tier 0 or coefficient read was found [assumed-absent; grepped the register, the review's evidence folder and DISCLOSURES].
  WHY whole economy at 1: the finding was stated on AU_K / AU_YSTAR_L, and coefficient 1 turns PROD_LAB + KDEEP into AU_PROD_TR, "trend
  productivity" in R421's words. No record of 1/sigma or market capital being weighed [assumed-absent].
- **Row IHK (§1.-1183, R445):** a dwelling stock term in the dwelling target. On eps_eff_bar dwelling investment is +1.78 / +1.58 / +1.79 % at
  Q27 against +1 (R0/MCE/HY, register line 603) [stated]. Effect on KDEEP, from the record's LR rows [inferred, identity
  real_wage = AU_RW_L + PROD_LAB + KDEEP, which holds on every arm to 1e-4]: at Q200 on eps_eff_bar R0, KDEEP = +0.0058 % while market k - e is
  -0.046 % (s_K x: -0.016 %). So dwellings and mining add about +0.022 % to the target's capital term, roughly +0.09 % of excess dwelling
  stock if mining is on its path. At Q100: -0.0002 % against -0.040 %. On eps_tot_perm R0 KDEEP is +0.27 % (mining capital; AU_KB_NM
  -0.025 %). Exact paths: the irf_vars read in F6.5.
- Disclosures 60 and 72 (e) give the form, not the coefficient or the capital object (A2's reading confirmed) [stated].

**4. Reference models [stated, PDF pages; texts `scratchpad/wp736.pg.txt`, `FR-BDF-update.pg.txt`, `ecb-base.pg.txt`].**
- FR-BDF 2019 eq (38), PDF p.39: `log P*_Q = c0 + sigma/(1-sigma)*log(1-alpha) - 1/(1-sigma)*log[1 - alpha*(Q'_K/gamma)^(1-sigma)] + log(W/(E*H))`,
  written on the TREND marginal return of capital and the efficient hourly wage. Restated as the VA price target, PDF p.44-45 (Table 4.4.2:
  sigma 0.53, alpha 0.26). Host eq (44), PDF p.45: `pi_Q = PV(pi*_Q) + beta0(p*_Q - p_Q)(-1) + beta1 pi_Q(-1) + beta2 y^ + (1-beta1-omega) pibar`,
  beta0 0.06.
- FR-BDF 2026 eq (4), PDF p.17 (section 3.1), restated PDF p.31 (Table 3.3.2: sigma 0.4951, alpha 0.21); host eq (16), PDF p.32, beta0 0.05,
  beta2 0.09. Market branches only.
- ECB-BASE (WP2315) eq (44), PDF p.34: GDP deflator NK Phillips curve. Marginal cost in GSW form is `-(alpha/(1-alpha))*y^ - w^ + alpha*k^`,
  "under the assumption that the capital gap is always closed" (PDF p.35). The demand deflators eq (46)-(47), PDF p.36. No capital-deepening
  level target; Cobb-Douglas alpha on the capital gap.
- **So:** FR-BDF's target is the market sector's CES frontier on market capital (K/E inside the MPK), i.e. coefficient 1/sigma on market
  (q - e). No reference reads dwellings or mining capital in the market price.

**5. Fix, Tier D, reads.**
- **Preferred: `mktdual`** = `AU_KDEEP = MKTCES - ref`, coefficient 1/sigma. MKTCES is the CES term copied verbatim from the live AU_QN_NM_L line
  (contemporaneous, ELS' with the market-heads leg, no gamma, no world-demand add-on). Fraction class throughout, no bridge.
  Alternatives, ranked: `mkt1` (object only), `wholedual` (coefficient only), the record `whole`.
- **No-shock path:** in Tier D the reference is a constant (pr_kd_ref = MKTCES at 2026Q2 = -0.0062298, the dbase row INV's F3 uses), so the
  path MOVES. **Landing form: re-point X_AU_KDREF** rather than add a second reference: the whole-economy term is replaced, not kept.
  (i) `apply_review_rows.m:252-253`: the AU_KDEEP equation becomes MKTCES - X_AU_KDREF and the target reads `au_kd_on*au_kd_c*AU_KDEEP(-1)`
  (new au_kd_c = 1/au_ces_sigma, a DERIVED value). (ii) `:463`: kdx = MKTCES on history (dbase AU_KB_NM, AU_ELS_L, AU_NSTAR_MKT_L,
  AU_NSTAR_L, X_AU_NMSREF), so the term is zero there. (iii) `auspac_baseline.m:1143`: kq = the same expression on sref (the all-terms-off
  pass). No re-estimation, history unmoved. Check that `build_joint_mce.m` needs nothing: it does not mention KDEEP [stated].
- **Patch** `tools/a3/dev_patch_pr_kdeep.py`. ENV `PR_KD_FORM` whole|wholedual|mkt1|mktdual (default mktdual), `PR_KD_C` (override),
  `PR_KD_REF`, `PR_WITH_INV=1` (applies INV's f2,f3 first, see risk 2). In mkt forms X_AU_KDREF becomes unread (Dynare warns; if it refuses,
  append `+0*X_AU_KDREF`).
- **What to read.**
  (a) The R0 LR mini rows `real_wage` and `AU_RW_L` on eps_pop_bar_B, eps_part_bar, eps_ustar_A, eps_eff_bar, eps_eff_wdr, eps_pibar_perm.
  First-order prediction [inferred, `lr_pred.txt`]: AU_RW_L does NOT move. Its long-run value is the price host's wedge,
  about -(au_pq_ygap_sr/au_ecm_pac_pq)*AU_YHAT_NM_DEM = -3.09 x (-0.0186) = +0.057 % on eps_eff_wdr R0 (record +0.054). That is the permanent
  market output gap from the world-demand capacity add-on, not the capital term. **So neither variant mends the pinned-open
  eps_eff_wdr/R0/AU_RW_L row.**
  What moves is `real_wage`, which on Q200 rows is predicted to be:

  | arm / regime | record | mkt1 | mktdual |
  |---|---|---|---|
  | eps_pop_bar_B R0 / MCE / HY (req 0) | -0.029 / -0.023 / -0.028 | -0.052 F / -0.049 / -0.051 F | -0.068 F / -0.074 F / -0.068 F |
  | eps_ustar_A R0 / MCE / HY (req 0) | -0.030 / -0.019 / -0.029 | -0.056 F / -0.047 / -0.056 F | -0.075 F (all three) |
  | eps_eff_bar R0 (req 1) | 1.001 | 0.979 | 0.964 |
  | eps_eff_wdr R0 / MCE / HY (req 1) | 1.048 / 1.046 / 1.045 | 1.054 F / 1.059 F / 1.054 F | 1.053 F / 1.073 F / 1.059 F |
  | eps_tot_perm R0 (report) | -0.375 | -0.655 | -0.663 |

  F = outside tolerance 0.05. eps_part_bar is as eps_pop_bar_B. eps_pibar_perm stays at or below 0.01.
  **Why:** the record's whole-economy term borrows dwellings' and mining's overshoot to offset AU_KB_NM's shortfall (0.947 against 1 at Q200
  on the population arm: INV's finding 2). The market term exposes that shortfall in the real wage. On the commodity arm it reverses row KD:
  mining capital no longer raises the market real wage.
  (b) Dev panel (R0 and MCE), CPI y/y and GDP on eps_eff_bar (record -0.215 / -0.170 pp), eps_pop_bar (-0.262 / -0.208), eps_tot_perm
  (+0.152 / +0.159), eps_i (-0.121 / -0.143), eps_s, eps_pQ_nm.
  Expected on impact [inferred]: a 1 % efficiency rise lowers the target 1 - 0.361 = 0.64 % (record), 0.65 % (mkt1), **0.34 %** (mktdual), so
  CPI disinflation on eps_eff_bar roughly halves in mktdual. On eps_pop_bar the target rises 0.36 / 0.35 / **0.66 %**, so the CPI fall shrinks
  and may change sign (a D3 sign cell). eps_tot_perm CPI rises more in the tail (the target no longer falls 0.27 %). eps_i: second order.
  (c) Real-wage paths: `irf_vars` in the workspace after each run (section 6), `log:AU_W, log:AU_PQ_NM, AU_KDEEP, AU_PQ_O, log:AU_KH,
  log:AU_KB_NM` on a held AU_EFF_L +0.01 and AU_POP_L/NSUP/LSUP +0.01.
- **Reject / stop rules.**
  - The null `whole` must give 0 sign / 0 move, or the patch is wrong.
  - mkt1 or mktdual ALONE is not a landing candidate if it adds LR FAIL rows (predicted above). It goes forward only combined with INV's F2+F3
    (`PR_WITH_INV=1`), and then only if every real_wage row is inside 0.05 at Q200.
  - Any class sign lost on GDP, unemployment or the policy rate.
  - In the workspace PF run (before any landing): W2 >= 1e-2 or AU_PQ_NM's W3e roots worse than the record's 0.99612 / 0.99790.
- **W2 and W3e, qualitatively [inferred].**
  W2 is the late/peak ratio of PE_MCE_AU_PQ_NM after +100 bp (8.426e-03 against 1e-2). A transitory rate shock leaves AU_KB_NM below path for
  decades (-0.012 % at Q200 R0). mktdual loads that tail at 0.659 against the record's 0.160 per % of AU_KB_NM; the record also nets the
  dwelling stock. So the target's late deviation and the W2 ratio RISE; the 16 % headroom may not hold for mktdual. mkt1 is about half that risk.
  W3e: its witness is the PERMANENT +10 % commodity level (pf_gates report line 36), the arm where the record's KDEEP carries mining capital
  (+0.27 % in R0). The market term removes that component and its slow complex mining cycle from the price target. If part of the target's slow
  tail (roots 0.99612 / 0.99790) is mining accumulation, W3e improves. If it is the nominal wage-price loop (the wage host's root is 1.00, no
  level correction), nothing changes. mktdual scales the market-capital component (root about 0.981; 0.988 with INV F3) by 1.86, which changes
  its amplitude, not its root.

## A2 F3. The price target's cyclical add-on AU_PQ_HAT

**1. Finding [stated].** `AU_PQ_TARGET = AU_PQ_O + AU_PQ_HAT*au_pq_hat_tw` (L2764). `AU_PQ_HAT = 0.334*HAT(-1) + 0.043*AU_YHAT_NM(-1)
- 0.021*AU_I_GAP(-1) + 0.007*AU_PI_GAP(-1) - 0.021*AU_U_GAP(-1)/100 + 0.4367*AU_PIW_GAP(-1) + 0*AU_TAU_GST_GAP(-1) + res_b_pqhat` (L2770;
`prices.mod:1038`). All six loadings are PORTED from the frozen reference's piQ_hat (`prices.m` rho_pQ_aux, a_pQ_*). The GST loading is
IMPOSED 0 (row AU2.F6, §1.-1177). Host (L2755): `+ au_pq_hat_tw*pe_pq_hat`.
**Correction to A2:** `au_pq_hat_tw = 0.01` is the HOST-UNIT BRIDGE (HAT is PERCENT, the target a log level), not a weight. Its economic weight
is 1 (`prices.mod:655-661, :1046-1054`). So the add-on is not small: steady-state gains are **+0.656 % of the price target per pp/q of wage-growth
gap** (0.4367/0.666), -0.032 per pp/q of policy-rate gap, +0.011 per pp/q of inflation gap. The output and unemployment legs are about 100x
weaker in their own units (fraction gaps into a percent law), as ported. The wage enters as a level in AU_PQ_O and again as a growth gap here.

**2. History [stated].** HAT is the reference's piQ_hat, kept as PAC component 2 (`prices.mod:888-905`, `kind dl` since ROW DB1.4, R195) when
the target was a price path (row 11.14). Under WP3 (R423-R425) the target became the trend-ULC markup and HAT stayed. Its weight was never
re-read under the new target [assumed-absent: no register entry found; A2 says the same].

**3. References [stated].** FR-BDF 2019 eq (38)/(44), PDF p.44-45, and 2026 eq (4)/(16), PDF p.31-32: the target is p*_Q alone; demand enters
the host short run (beta2 0.09; AUSPAC au_pq_ygap_sr 0.154). ECB-BASE eq (44): no target add-on.

**4. Place in the expectation and the strip [stated, h values from model_facts].**
- pe_pq_o (component 1, L2749) forecasts diff(AU_PQ_O) and loads AU_PQ_HAT(-1) at h = 0.
- pe_pq_hat (component 2, L2752) is the PV of HAT, entered at `au_pq_hat_tw`.
- So `au_pq_hat_tw = 0` removes HAT from the target AND its expectation together, and component 1 never read it: **no inconsistent expectation
  term is left.**
- One derived constant does read the weight: the FR-BDF anchor `au_pq_pitar` = 1 - L1 - GN - (h1 + tw*h2)[growth] - 100*(h1 + tw*h2)[PIBAR]
  (`prices.m:2318-2328`). With tw = 0 it becomes 0.3820856 - 0.0002125 = **0.3818730924325614** (h2[PIBAR] = -2.1253e-4, h2[growth] = 0), which
  keeps the host homogeneous on eps_pibar_perm. The constant h2 (1.03e-4) also leaves the no-shock path, which then moves slightly.
- **Landing form:** not a zero weight. Remove component 2 from `pac_target_info(pac_pq)` and the AU_PQ_TARGET line in `prices.mod`, then re-mint.
  A zero weight would leave a zero-loaded channel, the case pilot_gate WALL 6 exists to catch (`prices.mod:655-657`).
  Re-estimation of the host: the pilot re-estimates L1 on the new target.

**5. Tier D:** `DEV_SET="au_pq_hat_tw=0,au_pq_pitar=0.3818730924325614"` (no patch). [superseded] (a design-time test setting, not the model's value)
- READ the R0/MCE panel on eps_pQ_nm (record CPI y/y +1.100 / +1.102 pp at Q4), eps_c (+0.414 / +0.430), eps_g (+0.457 / +0.417), eps_i
  (-0.121 / -0.143), eps_s, and the LR row eps_pibar_perm.
- Expected [inferred]: shocks that raise wage growth lose part of their price persistence, so CPI on eps_pQ_nm, eps_c and eps_g is lower and
  earlier. eps_i: negligible (-0.008 % of target). The LR rows are unchanged; eps_pibar_perm is held by the re-derived anchor.
- **Decision rule:** strip at landing (the reference form; the loadings are ported, never estimated on Australian data) unless a class sign is
  lost on CPI, GDP or unemployment, or eps_pibar_perm's real_wage moves by more than 0.01. Then report for a ruling, with the cell sizes.

## Finding 12 (price part). GST pass-through: a ported impact loading beside a re-estimated speed

**1. Finding [stated].**
- `AU_PI_C` (L2947): `... + AU_TAU_GST_GAP*100*au_pc_gst + au_b_ecm_pc*(IO target(-1) - AU_P_C_L(-1) - AU_P_STAR_L(-1) - au_pc_lvl0) + ...`.
  au_pc_gst 0.05 is PORTED (`prices.m:75` pprod('alpha_GST'); "the GST leg stays ported", disclosure 61 (3a)). au_b_ecm_pc 0.05790
  (ESTIMATED, ROW DF (3a)), au_pc_rho 0.1475.
- `AU_TAU_GST_GAP = res_pq_taugst + 0.9*own(-1) + 0*AU_Y_GAP(-1)` (L2776; rho ported, cyclical loading imposed 0 by FC2).
  On history it is the (GST + sales taxes)/nominal-consumption rate less its own mean in each tax regime (`prices.m:204-218`, ROW SP.M2).
  **The 2000Q3 step is NOT in it.**
- Long run: a sustained gap g moves AU_P_C_L by 0.05/0.0579 x 100g = **0.864 x 100g**, 5 % in the first quarter.
- `AU_TLS_N` (L3640) books `+AU_TAU_GST_GAP*AU_EN_C` in full (row AU2.F2) and `AU_VN_NM` (L3499) is the residual, so the unpassed share comes
  out of market value added. Measured, AU2 (`evidence/audit2/irf_gst_AU2.txt`; +1 pp decaying at 0.9, R0): AU_P_C_L +0.050 at Q1, peak +0.247
  at Q12; market VA -0.91 % at Q1; property income -1.78 %.

**2. History [stated].** FC3 (§1.-1176: the x100 bridge); SP.M2 (§1.-952/-953, R304: the gap on data, within regime); AU2.F2 and F6 (§1.-1177;
audit 2 FINDINGS F2: "the tax comes out of margins until consumer prices, which pass it on slowly, catch up"); DF (3a) (§1.-1158/-1159).
Tier 0, `deflators_frbdf_2026-11-08/evidence/df_tier0.txt:30-36`: the GST gap's level in the short run x0 -11.3 (t -0.83), not identified.
**R104 (§1.-627) is the fiscal-volumes ruling** (NL5-D2 in volumes at launch relative prices), not GST pass-through; D's report cites it for
its finding 6.

**3. References [stated].** FR-BDF 2019, PDF p.78 eq (78): the deflators are modelled EXCLUDING VAT and `P_C+vat = (1 + tau_C)*P_C` (tax rate
exogenous). FR-BDF 2026, PDF p.60 (printed 57): the same. **Pass-through 1, at once, by identity.** ECB-BASE: no tax term in the deflator
block, eq (46)-(47), PDF p.36; product taxes are a fiscal base, PDF p.22 [stated as read].

**4. What it should be, and the fix [inferred from L3499, L3640].**
- With volumes and the basic-price VA deflators fixed, market VA is unchanged iff dEN_C = dTLS_N:
  dp*EN_C = tau_C*dp*EN_C + dg*EN_C, so **dp = dg/(1 - tau_C)**. tau_C is the product-tax rate on consumption (au_tlsp_cnr 0.0963, rent
  0.0194; blend about 0.08), so the exact value is 1.09-1.11; 1 is the first-order value, FR-BDF's (1+tau) identity.
- Preferred, `lvl`:
  `AU_PI_C = ... + pr_gst_sr*100*(diff(G) - au_pc_rho*diff(G(-1))) + au_b_ecm_pc*( ... - au_pc_lvl0 + pr_gst_lr*100*G(-1) ) + ...`,
  G = AU_TAU_GST_GAP (fraction; x100 into the percent law, visible).
  - The long run is pr_gst_lr BY CONSTRUCTION (the EC level carries the tax).
  - The quasi-difference stops the own lag from carrying the impact on, so pr_gst_sr = pr_gst_lr is FR-BDF's identity exactly (a level step,
    EC idle). pr_gst_sr < pr_gst_lr leaves the rest to the EC at 0.058 (half-life about 12 q).
  - Alternatives: plain difference (PR_GST_QD=0; overshoots by 1/(1-rho) = 1.17); the record.
- No-shock path: moves slightly (the launch gap 0.0014 decays at 0.9 and the level now follows it).
- **Landing form: a re-estimation of `prices.m` ROW DF (3a)** and the AU_PI_C law in `prices.mod:1853`.
  - pr_gst_lr IMPOSED (1 or 1/(1 - tau_C), disclosed).
  - pr_gst_sr ESTIMATED on the RAW rate (`data/tax_rates_q.csv` gst_rate, which carries 2000Q3). The within-regime gap cannot identify it.
  - The joint law keeps reading the gap (the regime mean is a constant absorbed by au_pc_lvl0's launch-zero rule); res_AU_PI_C re-derived (Check H).
  - No reference exogenous.

**5. Tier D.**
- `tools/a3/dev_patch_pr_gst.py`. ENV `PR_GST_FORM` record|lvl (default lvl), `PR_GST_LR` (1.0), `PR_GST_SR` (= LR), `PR_GST_QD` (1).
- No class or LR arm moves the GST gap (au_tau_gst_y = 0), so the dev panel is a NULL: expect 0 sign / 0 move [inferred].
- The read is a **sustained GST arm: `irf_vars` with `IV_SET="au_tau_gst_rho=1"` and `IV_EXO=res_pq_taugst:0.01`** (a permanent +1 pp step;
  both paths share the setting), R0, section 6. Read AU_P_C_L, AU_PI_C, AU_PI_AU, log AU_VN_NM, log AU_TLS_N, log AU_PROPN, log AU_HH_COR,
  AU_YH_DIS_REP and AU_B_G at Q1/4/20/200.
- Expected [inferred]: record AU_P_C_L +0.05 at Q1, toward +0.86 in the long run, market VA down for years and about 14 % permanently.
  lvl (1/1): +1.00 at Q1 and after, market VA about 0, consumption lower (the tax on real income).
  lvl with sr 0.42 (the preview): +0.42 at Q1, about +0.81 at Q20.
  CPI receives the deflator's move at the core weight 0.695 (AU_PI_AU, L2953; the food, energy and rent legs carry no GST).
- **Reject:** any class cell moves (the patch leaked); AU_P_C_L at Q200 not within 0.01 of 100 x pr_gst_lr x 0.01 (the algebra is wrong).

**6. Data test** `tools/a3/pr_gst_t0.m` (CWD auspac/blocks; control C-R reproduces DF (3a) to 1e-10).
- Forms: A (record form, GST level free), B (proposed form on the gap), C (on the raw rate), C2 (impact on the two-quarter change: the
  revenue-based rate reaches its new level a quarter after prices, 2000Q3 +1.66 pp, Q4 +1.12 pp).
- Rule in the header (G1 long run imposed at 1 unless C rejects it; G2 impact estimated if C's t >= 1.96, else the identity; G3 the EC kept
  unless C moves it by 2 s.e.). **The rule was written after the preview was computed: it is not blind.**
- [preview, primary]: A loading 0.016 (t 0.15), implied long run 0.28 (se 1.9). B theta 0.89 (se 1.58), impact -0.17 (t -0.66): not identified.
  **C theta 0.77 (se 0.29; t vs 1 -0.79), impact 0.42 (t 3.7), EC 0.065**; ex-2020-21 theta 0.92, impact 0.50. C2 theta 0.89 / 1.06, impact
  0.23 / 0.29.
- So by the rule: the long run imposed at 1, the impact estimated (about 0.4, bracket 0.23-0.50), the EC kept.

## A2 F7. The non-energy import deflator: impact pass-through above the long run

**1. Finding [stated].**
- `AU_PI_M_NE = rho*own(-1) + alpha*100*dlog AU_PQ_NM + (pibar)(1-rho-alpha) + au_pmne_sr*d AU_PCM_AUD_L + au_pmne_ecm*(AU_P_M_NE_STAR_L(-1)
  - AU_P_STAR_L(-1) - AU_P_M_NE_L(-1))` (L2902; `prices.mod:1681`), `AU_P_M_NE_STAR_L = AU_P_QNM_L + (AU_PCM_AUD_L - AU_PQ_NM_CYC)*(1-au_pmne_w)`
  (L2899).
- rho 0.1135, alpha 0.0759, sr 0.6467, ecm 0.0182 (all ESTIMATED, DF (1a), t 15.5 on sr, 2.3 on ecm); au_pmne_w 0.44 PORTED, so the foreign
  long-run weight is 0.56.
- Impact 0.647, 0.730 cumulated through the own lag, against a long run of 0.56; the excess unwinds at 0.018 (half-life about 38 q).

**2. History [stated].**
- The ll era: the AU Engle-Granger estimate gave a VA weight of 0.43, unconstrained FX pass-through 0.96 (`research/MODEL_HISTORY_AND_FINDINGS.md:496,
  :1023`), shipped as beta0_pm 0.44 (`archive/au_pac.mod:1758`).
- DF (1a) (§1.-1158/-1159, disclosure 61 (1a)): the short run was re-estimated ON the ported target because "no weight cointegrates".
  `df_tier0.txt:4-11`: free long run b_CM 1.39 (EG ADF -2.47 against -3.77); ported weights ADF -2.41 against -3.37.
- The MODEL_HISTORY note "est 0.43 ~= FR-BDF" compares the AU VA weight with FR-BDF's FOREIGN weight (0.44): see 3 [inferred].

**3. References [stated].** FR-BDF 2019 eq (88)-(89), PDF p.84-85, Table 4.7.10 PDF p.86: long run 0.56 on **p_Q** and 0.44 on the competitors'
price; short run 0.21 on pi_CM; EC 0.07. Its impact is BELOW its long run (no overshoot). ECB-BASE eq (46)-(47), PDF p.36: IO weights imposed,
dynamic homogeneity imposed.

**4-6. Fix, Tier D and data.**
- The question is data first. `tools/a3/pr_import_deflator_t0.m` (CWD auspac/blocks) runs the block's own regression with the EC gap split as
  lamD*D(-1) + lamR*R(-1). The record's gap is exactly D + 0.56R (asserted, 1.4e-14 in the preview), so theta = lamR/lamD is the FREE long-run
  weight. Control C-R reproduces DF (1a) to 1e-10.
- Rule (header): R1 re-weight only if lamD t >= 1.96, theta in [0, 1] and theta differs from 0.56 at 5 %; R2 otherwise close by measurement
  and disclose; R3 the overshoot "supported" only if theta - sr/(1-rho) <= -1.96 s.e.
- [preview]: theta 0.72 (se 0.44; lamD t 1.50), ex-2020-21 0.26 (se 1.3), to 2019Q4 0.12 (se 2.1); theta minus the cumulated 0.73: t -0.02.
  So R2 and R3: the data cannot tell the ported long run from the short run's 0.73, and the EC itself is unidentified once the weight is free.
- **Tier D: not worth running for a decision** (no candidate survives the rule in preview). An optional sensitivity bracket only:
  `DEV_SET="au_pmne_w=0.27"` (long run = cumulated short run, no overshoot) on C=eps_s,eps_tot_perm,eps_i. That sizes what the unidentified [superseded] (a design-time test setting, not the model's value)
  overshoot is worth in CPI. It moves the launch EC gap (R at launch is not zero), so it is not a landing form.

## 6. Commands (Tier D; one MATLAB at a time)

```
cd /Users/davidstephan/Documents/AUSPAC && source auspac/aux/auspac_env.sh
T=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/close_out_2026-11-13/tools/a3
E=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/close_out_2026-11-13/evidence/a3; mkdir -p $E
C=eps_i,eps_c,eps_g,eps_s,eps_pQ_nm,eps_eff_bar,eps_pop_bar,eps_tot_perm,eps_wdr
LR=eps_pop_bar_B,eps_part_bar,eps_ustar_A,eps_eff_bar,eps_eff_wdr,eps_pibar_perm
X="DEV_MCE=1 DEV_CERTS=$C DEV_LR_ARMS=$LR"
# F6: null, the two departures separately, then both, then both on INV's F2(q)+F3
env ${=X} DEV_PATCH=$T/dev_patch_pr_kdeep.py PR_KD_FORM=whole zsh auspac/run_dev.sh PRKD0
env ${=X} DEV_PATCH=$T/dev_patch_pr_kdeep.py PR_KD_FORM=wholedual zsh auspac/run_dev.sh PRKDwd
env ${=X} DEV_PATCH=$T/dev_patch_pr_kdeep.py PR_KD_FORM=mkt1 DEV_PATHS=$E/PRKDm1_paths.txt zsh auspac/run_dev.sh PRKDm1
env ${=X} DEV_PATCH=$T/dev_patch_pr_kdeep.py PR_KD_FORM=mktdual DEV_PATHS=$E/PRKDmd_paths.txt zsh auspac/run_dev.sh PRKDmd
env ${=X} DEV_PATCH=$T/dev_patch_pr_kdeep.py PR_KD_FORM=mktdual PR_WITH_INV=1 INV_PATCHES=f2,f3 INV_F2_FORM=q INV_F2_PSI=1 zsh auspac/run_dev.sh PRKDmdINV
#   (control for that last one: INV's own INVF23b run, specs/a3/INV.md section 6)
# the real-wage paths, after each run above (the variant's joint is left in the workspace; repeat with the tag changed)
cd ${AUSPAC_DEV_WS:-$HOME/AUSPAC_devws}/auspac/model && for A in "AU_EFF_L:0.01" "AU_POP_L:0.01,AU_NSUP_L:0.01,AU_LSUP_L:0.01"; do \
  IV_EXO=$A IV_HOLD=1 IV_T=200 IV_Q="1 4 8 20 40 80 120 160 200" IV_TAG=PRKDmd \
  IV_VARS=log:AU_W,log:AU_PQ_NM,AU_PQ_O,AU_KDEEP,AU_RW_L,log:AU_KH,log:AU_KB_NM,log:AU_K,AU_PI_AU IV_OUT=$E/PRKDmd_${A%%:*}.txt \
  $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$T/..'); irf_vars"; done; cd -
# F3: the HAT strip (no patch)
env ${=X} DEV_SET="au_pq_hat_tw=0,au_pq_pitar=0.3818730924325614" zsh auspac/run_dev.sh PRHAT0   # [superseded] a design-time test setting, not the model's value
# F12: the null panel, then the sustained GST arm on record / lvl 1:1 / lvl impact 0.42 / lvl LR 1.1
env ${=X} DEV_PATCH=$T/dev_patch_pr_gst.py PR_GST_FORM=record DEV_SKIP_LR=1 zsh auspac/run_dev.sh PRGST0
#   (then irf_vars below, tag record)
env ${=X} DEV_PATCH=$T/dev_patch_pr_gst.py PR_GST_FORM=lvl zsh auspac/run_dev.sh PRGST1
cd ${AUSPAC_DEV_WS:-$HOME/AUSPAC_devws}/auspac/model && IV_SET="au_tau_gst_rho=1" IV_EXO=res_pq_taugst:0.01 IV_T=200 IV_Q="1 2 4 8 20 40 80 200" \
  IV_VARS=AU_TAU_GST_GAP,AU_P_C_L,AU_PI_C,AU_PI_AU,log:AU_VN_NM,log:AU_TLS_N,log:AU_PROPN,log:AU_HH_COR,AU_YH_DIS_REP,AU_B_G IV_TAG=PRGST1 \
  IV_OUT=$E/PRGST1_step.txt $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$T/..'); irf_vars"; cd -
#   repeat run_dev + irf_vars with PR_GST_SR=0.42 (PRGST2) and PR_GST_LR=1.1 (PRGST3)
# the data tests (MATLAB, about a minute each)
cd auspac/blocks && $AUSPAC_MATLAB -batch "addpath('$T'); pr_import_deflator_t0" && $AUSPAC_MATLAB -batch "addpath('$T'); pr_gst_t0"; cd -
```
DEV_SET runs before DEV_PATCH, so PR_* values are swept by environment (one run each). The two patches edit different lines and chain safely
(validated: kdeep then gst exit 0). Every Tier D result is NOT scoreable. F6 needs a workspace PF run (W2, W3e) and the full LR probe before any
screen.

## 7. Validation of the patches (copies of the live joint; scratch `.../scratchpad/a3_PR/`)

- `dev_patch_pr_kdeep.py`:
  - whole: exit 0, 3 lines (null: coefficient 1); wholedual: 3; mkt1: 6; mktdual: 6; mktdual with PR_WITH_INV=1 (f2 q psi 1, f3): 14.
  - A second application, or PR_KD_FORM=xx, exits 1.
  - Control: MKTCES + ELS' + gamma + the world-demand add-on rebuilds the dbase's AU_QN_NM_L at 2026Q2 to 0.0e+00.
- `dev_patch_pr_gst.py`: record: exit 0, 0 lines; lvl: exit 0, 5 lines; PR_GST_SR=0.42 PR_GST_QD=0: exit 0; a second application exits 1;
  kdeep then gst on one joint: exit 0. Balanced parentheses asserted.
- Not verified: Dynare preprocessing of the patched joints, and the MATLAB drafts (never run here; their logic is mirrored by the preview,
  whose record controls reproduce the joint to 1e-10). The main session's first runs are those checks.

Diff, mktdual (declarations omitted):
```
> pr_kd_c = 1.8635855385762208;   > pr_kd_ref = -0.006229790676548058;
< AU_PQ_O =  res_AU_PQ_O+log(AU_W)+au_pq_c0-AU_PROD_LAB-au_kd_on*AU_KDEEP(-1);
> AU_PQ_O =  res_AU_PQ_O+log(AU_W)+au_pq_c0-AU_PROD_LAB-au_kd_on*pr_kd_c*AU_KDEEP(-1);
< AU_KDEEP =  AU_YSTAR_L-AU_ELS_L-X_AU_KDREF;
> AU_KDEEP =  au_ces_sigma/(au_ces_sigma-1)*log(1-au_ces_alpha+au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_KB_NM)
     -(AU_ELS_L+au_gm_on*(AU_NSTAR_MKT_L(-1)-AU_NSTAR_L(-1)-X_AU_NMSREF))-au_ces_kl0_nm)))-pr_kd_ref;
```
Diff, GST lvl (the IO target inside the EC bracket elided as `...`):
```
> pr_gst_lr = 1.0;   > pr_gst_sr = 1.0;
< ...+AU_TAU_GST_GAP*100*au_pc_gst+au_b_ecm_pc*(...-AU_P_C_L(-1)-AU_P_STAR_L(-1)-au_pc_lvl0)+...
> ...+pr_gst_sr*100*(diff(AU_TAU_GST_GAP)-au_pc_rho*diff(AU_TAU_GST_GAP(-1)))+au_b_ecm_pc*(...-AU_P_C_L(-1)-AU_P_STAR_L(-1)-au_pc_lvl0
     +pr_gst_lr*100*AU_TAU_GST_GAP(-1))+...
```

## 8. Risks

1. **F6 alone adds LR FAIL rows** (real_wage on the population, participation and NAIRU arms, and eps_eff_wdr in every regime; F6.5).
   They are INV finding 2 (AU_KB_NM 5-8 % short at Q200) seen through the real wage; the record hid it.
   So F6 should be sequenced WITH or AFTER INV F2+F3 (PR_WITH_INV=1). The pinned eps_eff_wdr/R0/AU_RW_L row is a separate defect: the
   world-demand capacity add-on opens a permanent market output gap that the price host turns into a price wedge (about 3.1 x the gap). Neither
   F6 variant addresses it; it belongs with the trade/supply group.
2. W2 (8.43e-03 against 1e-2): mktdual raises the target's loading on the slow AU_KB_NM tail fourfold. W3e (open on this host): could improve
   (the commodity witness loses mining capital) or not move (the wage-price loop). A workspace PF run is owed before any screen.
3. D3 sign cells: CPI after eps_pop_bar may change sign under mktdual. eps_tot_perm reverses row KD's real-wage effect (-0.375 to -0.66 %).
4. F3: landing as a component removal needs a re-mint; a zero weight would trip WALL 6.
5. F12: history carries the 2000Q3 step in res_AU_PI_C, not in the gap. The impact estimate leans on one event, and the revenue-based rate lags
   prices by a quarter (C against C2: 0.42 against 0.23).
6. F7: closed by measurement in preview; nothing to land.

## 9. Summary (15 lines)

1. F6: the price target nets WHOLE-economy capital (39 % dwellings, 16 % mining and farm) at coefficient 1, which is the Cobb-Douglas frontier.
2. F6 algebra (the model's CES): p* = c0 + w - a - (1/sigma)(q - e')_market, so the coefficient is 1/sigma = 1.864 with AU_PROD_LAB at 1; R423 ruled this form, R424 dropped it for drift.
3. F6 patch `dev_patch_pr_kdeep.py` PR_KD_FORM whole|wholedual|mkt1|mktdual (+PR_WITH_INV); `run_dev.sh PRKD0/PRKDwd/PRKDm1/PRKDmd/PRKDmdINV`.
4. F6 prediction: AU_RW_L does not move (host wedge, 3.1 x the output gap); real_wage FAILS on pop/ustar/eff_wdr unless AU_KB_NM converges.
5. F6 rule: null 0/0; land only combined with INV F2+F3 and every real_wage row inside 0.05; then W2 < 1e-2 and W3e no worse in the PF run.
6. F6 landing: re-point X_AU_KDREF to the market CES term (apply_review_rows.m:252-253, :463; auspac_baseline.m:1143), au_kd_c = 1/sigma.
7. F3: au_pq_hat_tw 0.01 is a unit bridge; HAT's real weight is 1 (+0.66 % of target per pp/q wage-growth gap); FR-BDF has p* alone.
8. F3 test: `DEV_SET="au_pq_hat_tw=0,au_pq_pitar=0.3818730924325614"`; the expectation stays consistent (component 1 never reads HAT). [superseded] (a design-time test setting, not the model's value)
9. F3 rule: strip (remove component 2, re-mint) unless a CPI/GDP/u sign is lost or eps_pibar_perm moves > 0.01.
10. F12: GST enters AU_PI_C as a level at ported 0.05 beside EC 0.0579: long run 0.86, 5 % at once; the rest comes out of market VA.
11. F12 fix: the gap inside the EC level (pr_gst_lr, 1 or 1/(1-tau_C)) plus a quasi-differenced impact (pr_gst_sr); FR-BDF's (1+tau) identity.
12. F12 patch `dev_patch_pr_gst.py`; null panel PRGST0, then the step arm `irf_vars IV_SET=au_tau_gst_rho=1 IV_EXO=res_pq_taugst:0.01`.
13. F12 data `pr_gst_t0.m`: LR imposed 1 unless rejected; impact estimated on the RAW rate (preview: LR 0.77-0.92 not rejected, impact 0.42 t 3.7).
14. F7: impact 0.647 (0.73 cumulated) over a ported 0.56 long run; `pr_import_deflator_t0.m` frees the weight (rule R1/R2/R3).
15. F7 preview: theta 0.72 (se 0.44), EC unidentified: close by measurement and disclose; Tier D not needed (optional DEV_SET au_pmne_w=0.27). [superseded] (a design-time test setting, not the model's value)
