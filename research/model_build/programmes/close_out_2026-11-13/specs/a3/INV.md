# Programme A3, group INV: what ties business (and partly dwelling) investment to the LEVEL of output and capital (audit 3, findings 1-3)

<!-- model-sha1: 124cabfbb2df2dee114436db1dadc4d7e4f70f5f | repo-head: 609bb05 | flags:  | written: 2026-11-17 -->

Design agent, 2026-11-17, read-only on the model (no MATLAB, no Dynare). Basis: the live joint `auspac/model/consumption_joint.mod`
(124cabfbb2df, `model_facts --check` FRESH); line numbers are the joint's. Tags: [stated] = read in code or a report; [inferred] =
my reading or arithmetic; [preview] = a Python computation on `auspac/data/dbase_updated.mat` that mirrors the deliverable data test
(`/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/6dbfea0c-982e-4158-bed0-6b56dea61167/scratchpad/a3_INV/preview2.py`,
output `preview2_out.txt` beside it). A preview is a data computation, NOT the block's estimate and NOT a model run; the main session's
MATLAB run of `tools/a3/inv_stock_t0.m` is the measurement. Nothing in this spec was simulated.

Deliverables (all under `research/model_build/programmes/close_out_2026-11-13/tools/a3/`): `dev_patch_inv_f1.py`, `dev_patch_inv_f2.py`,
`dev_patch_inv_f3.py`, the combined wrapper `dev_patch_inv.py` (+ helper `inv_common.py`), the data test `inv_stock_t0.m`.

## 0. The three findings are one mechanism

The non-mining business-investment target is `AU_IB_NM_TARGET = AU_IB_NM_O + AU_IB_NM_HAT` (L2551), `AU_IB_NM_O = const + AU_ELS_L(-1)`
(L2548): a trend-labour scale plus a smoothed cyclical state whose only activity input is a growth filter (finding 1). Nothing in it
sees the capital stock (finding 2) or capital's contribution to output (finding 3). FR-BDF / ECB-BASE / ECB-MC all scale the target on
ACTUAL output, which (a) carries a level output gap, (b) carries capital, and so (c) gives the stock-flow loop its long-run elasticity.
The algebra below (F3.3) shows that F2 and F3 enter one first-order stock equation, so they must be designed together.

## F1. The cyclical state reads a growth filter, not a level gap

**1. Finding, equations [stated].**
- `AU_YHAT_NM` (L3346): `AU_YHAT_NM = au_rho_ynm*AU_YHAT_NM(-1) + AU_EPS_Q + AU_YHAT_DOM - diff(log(AU_IB_M))*au_ldsh_ibm`, with
  `AU_YHAT_DOM` (L3343) = share-weighted demand GROWTH less trend growth. `au_rho_ynm` = 0.3 (PORTED, `provenance_pin.txt`).
- Business hat (L2560): `AU_IB_NM_HAT = rho_ib_aux_w*AU_IB_NM_HAT(-1) + (1-rho_ib_aux_w)*(AU_YHAT_NM(-1) + AU_RKB_GAP(-1)*sigma_nm_w)
  + res_b_ibhat`; `rho_ib_aux_w` 0.694 (ported rho_ib_aux), `sigma_nm_w` -0.21690 (= -sigma_nm/uc_k_ss, derived; P67C bridge).
  Block source `auspac/blocks/business_inv.mod:273-274` (the belief law, cherrypicked as the live law); history built on AU_YHAT_NM in
  `business_inv.m:161-169`.
- Dwelling hat (L2695): `... + (bc_w_qn_m*AU_QM_GAP(-1) + AU_YHAT_NM(-1)*(bc_w_qn_nm+bc_w_qn_ag) + ...)*au_ih_hat_y + ...`;
  `au_ih_hat_rho` 0.699, `au_ih_hat_y` 0.301 (ported, `dwelling.m:56-57`, sum asserted 1), bc_w_qn_nm 0.583, bc_w_qn_ag 0.0213.
- Other readers of `AU_YHAT_NM(-1)`: every R0/HY expectation line (h on it: binv comp2 0.0120, ih comp2 0.0029, l comp2 0.0097, pq comp2
  0.0140, consumption comp2 0.249 and comp3 0.162) and `AU_PQ_HAT` (L2770, au_pq_hat_y 0.043).
- The level gap exists: `AU_YHAT_NM_DEM = au_w_qn_nm*(log(AU_Q_NM) - AU_QN_NM_L - AU_QADJ_NM)` (L3475, au_w_qn_nm 0.583), a weighted
  CONTRIBUTION, so the market gap is `G = AU_YHAT_NM_DEM/au_w_qn_nm` (fraction class, as AU_YHAT_NM; no unit bridge).
- History [preview]: G is stationary now (trend +0.0014 pp/q, sd 0.014, AR(1) 0.705); AU_YHAT_NM sd 0.011, AR(1) 0.116, corr 0.36 with G.
  The belief core already treats AU_YHAT_NM as a persistent level gap: `belief_core_eqns.inc:39-40`, `bc_lambda_q` 0.6769 [stated].

**2. History.**
- The device to copy (N1.13, §1.-493; R375 'gapt', §1.-1070; review row 3.1 'gapm', §1.-1169) [stated]: the hours hat reads the market
  gap in quasi-difference form so the hat's output part EQUALS the gap, `AU_L_HAT = au_l_hat_rho*AU_L_HAT(-1) + au_nlive*au_n_mkt_w*
  ((AU_YHAT_NM_DEM - au_l_hat_rho*AU_YHAT_NM_DEM(-1))/au_w_qn_nm + au_n_rw*AU_RW_L(-1)) + ...` (L2743; `apply_live_n_target.m:99`). MCE
  references it (`build_joint_mce.m:405-408`: `- X_AU_YGAPREF` inside the quasi-difference, marker au_l_ref_m) so the leg is zero at
  the terminal; N4.3 recorded that reference as "~0 (the rebased no-shock output gap)".
- §1.-1001 (SP.DY1) [stated]: the symptom. The live hours hat is forced by a level gap, the belief companion that mints pe_l_hat by
  AU_YHAT_NM (a third the size on eps_i, positive from Q12), so the R0 expectation had the wrong sign; Check N's class. Fixed for hours
  by SP.DY1a (§1.-1004: the companion forced by an estimated Okun projection on a VAR member).
- R355 (§1.-1050, E7) [stated]: AU_YHAT_NM's legs are de-drifted with constants on history and with AU_G_QNM in simulation; "a coherent
  fix is a re-specification of the accumulator, filed". INV_F1_LAWS=state below is that re-specification.
- §1.-188 (M5 step E) refused AU_YHAT_NM_DEM in the host because it then TRENDED (-0.0828 %/q) [stated]; since the rebase it is a level
  gap ("a LEVEL-defined gap since the rebase", apply_live_n_target.m row 3.1 note) and stationary [preview]: that objection is void.
- R2 level leg `au_binv_ylev*AU_YHAT_NM_DEM(-1)` in the HOST (2026-08-31): killed twice (ratchet, then its half-life clause;
  `business_inv.mod:431-450`) [stated]. A level term in a growth equation, on the then-accumulator: F1 does not repeat it (F1 is in the
  target's companion, a level relation).
- **Disclosure 42 / SP.K6 (§1.-863..-867, R249-R252), what was tested [stated]:** `+ au_binv_qtar*AU_Y_GAP(-1)` in the LIVE TREND target
  `AU_IB_NM_O`, au_binv_qtar 1 IMPOSED (`apply_SP_K6.py`): the ECONOMY-WIDE output gap, UNSMOOTHED, lag 1, at unit loading, visible to
  the R0 expectation through diff(AU_IB_NM_O(-1)) and the growth-neutrality term. Tier 0: data indifferent (BIC -669.23 vs record
  -669.20; free loading 2.09, s.e. 11.2). Clone passed; the live battery SPK6L1 was killed on D5 by W3e's horizon witness: 1.34e-2 (EC
  0.096) and 1.26e-2 (EC 0.07) against the bar 1e-2, record 8.56e-3; every host root passed (max 0.98896 vs 0.99288). R252: reverted.
  The witness metric has since changed (R287/R365, bar 3e-3 under R407, "v2"), so those numbers do not compare directly with today's.
  **Margin today** (`auspac/gates/pf_gates_auspac_report.txt`, 2026-11-17 16:20) [stated]: witness max v2 2.54e-3 (AU_HH_COR) against
  3e-3 (15 % headroom); AU_IB_NM's own v2 1.36e-3, roots 0.9706/0.9285; AU_IH roots 0.9610/**0.9891** (0.0038 below 0.99288); AU_HH_COR
  0.9860. **Not to repeat:** an unsmoothed aggregate gap at unit loading inside AU_IB_NM_O.

**3. Reference models [stated, PDF pages from `references/`].** FR-BDF 2019 eq (63), PDF p.64 (printed 61): `log I*_B = a0 + q_t -
sigma*log r_KB,t-1 + log(I*/K*)`, q = log market value added (ACTUAL, unsmoothed, current); the host eq (64), PDF p.65, replaces the
expectation by PV(dq^) - sigma*PV(dlog r^_KB), PVs of the target's components as GAPS from trend, plus beta3 on (dq - dq_bar). FR-BDF
2026 eq (44), PDF p.53 (printed 50): the same target (sigma 0.4951); eq (46), PDF p.55: PV(dq^) + PV(dq_bar) - sigma*PV(dlog r^_KB) -
sigma*PV(dlog r_bar_KB). ECB-BASE (WP 2315) eq (11)-(13), PDF p.19 (printed 18): `K* = S^K*Y/UC`, `IB* = (G^K + delta)*K*`, Y actual
GDP; eq (14): the PAC expectation is E_{t-1} sum d_j*dib*_{t+j}, the PV of expected changes of the SAME target. ECB-MC eq (10)-(11),
PDF p.37 (printed 36), identical; its code (Appendix E, PDF p.70): `DE_BU_OITR = DE_BU_Y_ITR*DE_YER*(DE_H_Q_YER/100 + DE_BU_D_ITR/100)`,
actual real GDP, unsmoothed. **No reference smooths output inside the target; none has a capital-stock term; the scale is ACTUAL
output in all four; each expectation is the PV of expected changes of the target (FR-BDF: of its trend and gap components).**
AUSPAC's smoothing at 0.694 is the frozen reference's companion form (production `ib_hat`), not FR-BDF's.

**4. Fix.** Preferred: put G in place of AU_YHAT_NM in the two hat laws (INV_F1_LAWS=both), own smoothing (an object swap; the hats'
long-run weight stays 1), weight dial `inv_f1_w`. Algebra (business; dwelling identical with its own rho and the nm+ag weight):
`HAT = rho*HAT(-1) + (1-rho)*[(1-w)*AU_YHAT_NM(-1) + w*AU_YHAT_NM_DEM(-1)/au_w_qn_nm + sigma_nm_w*AU_RKB_GAP(-1)]`.
Alternatives, ranked: (b) unsmoothed, INV_F1_S=0: `+ w*(AU_YHAT_NM_DEM(-1) - rho*AU_YHAT_NM_DEM(-2))/au_w_qn_nm` so the hat's output
part equals G(-1) exactly (the hours device; nearest the references, nearest SP.K6's W3e risk); (c) INV_F1_S=s: G smoothed at s via
a new state `AU_INV_YLS_* = s*own(-1) + (1-s)*G(-1)`, read as (YLS - rho*YLS(-1)) (s = rho reproduces (a), s = 0 reproduces (b));
(d) INV_F1_LAWS=state: `AU_YHAT_NM = G + AU_EPS_Q` (R355's re-specification; makes the live state the persistent level gap the belief
core already assumes, and moves every reader incl. consumption's R0 expectation, h 0.249/0.162: widest).
- No-shock path: moves slightly (the hats' history is the old object; G's no-shock path is near zero since the rebase) [inferred].
- Landing form (preferred, no re-estimation): GAP FORM on the object difference, in `apply_review_rows.m` with a gate `au_inv_y_on`:
  `+ (1-rho)*w*((G(-1) - AU_YHAT_NM(-1)) - X_AU_GNMREF)`, X_AU_GNMREF = the realised (G - AU_YHAT_NM)(-1) on history and the all-terms-off
  no-shock path in `auspac_baseline.m` (the IHK/KD fill idiom) so history, estimates and the no-shock path do not move; the dwelling law
  the same. The h vectors keep forecasting the old object (§1.-1001's class; disclose; the cure is (d), or SP.DY1a's projection device
  in `business_inv.m`/`dwelling.m`). `build_joint_mce.m` needs no new reference if G's no-shock path is ~0 at the terminal [inferred;
  verify in the workspace PF run].

**5. Tier D (the patch, how to run, what to read).** `tools/a3/dev_patch_inv_f1.py` (or the wrapper with INV_PATCHES=f1).
ENV: `INV_F1_LAWS` both|ib|ih|state; `INV_F1_W` (default 1); `INV_F1_S` own|0|s (s needs `AUSPAC_SCRATCH_ZERO_FILL=1`).
Commands: see section 6. READ (R0 and MCE, peaks and DEV_PATHS paths to Q80): business and dwelling investment and GDP on eps_i, eps_g,
eps_c, eps_wdr, eps_eff_bar, eps_tot_perm. Expected [inferred]: the level gap stays negative while output is below potential, so after
eps_i business investment falls deeper and later than the record's R0 -0.635 @Q11 / MCE -0.582 @Q14 (band -3.3..-0.67), dwellings
deeper than -0.496 / -0.441; eps_g and eps_c investment larger and more persistent (+0.79/+0.69, +0.68/+0.66); eps_wdr less negative
(-0.114/-0.037, band +0.165..0.55); eps_eff_bar business-investment peak (+1.40 @Q18) lower early (potential leads demand); long-run rows
unchanged. **Reject** (a dial-down to w < 1 first, then drop) if: any class sign lost on business investment, dwellings, GDP or the
unemployment gap; eps_i business investment LESS negative than the record in either regime; or, in the workspace PF run that must
follow before any landing, W3e's witness > 3e-3 or the AU_IH / AU_IB_NM / AU_HH_COR late roots > 0.99288, or W2 >= 1e-2.

**6. Data.** `inv_stock_t0.m` PART 3 refits the host with the hat rebuilt on G (own and unsmoothed) at the record's speeds. Rule (fixed
in the script): F1 proceeds unless BIC worsens by > 6. [preview: BIC change -0.01 (own) and -0.01 (unsmoothed) on 113 q: indifferent,
as SP.K6 was.]

**7. Risks.** W3e witness and the dwelling host root (0.9891, nearest the wall; R446's -0.47 test already pushed the CONSUMPTION host over
via dwellings); W2 (8.77e-03 on IHKL1 against 1e-2; larger dwelling swings lengthen the tail W2 reads, §ROW_OI); `state` mode moves
consumption's R0 expectation and AU_PQ_HAT (D3 sign cells).

## F2. Business capital has no stock term

**1. Finding [stated].** Host (L2545): `diff(log(AU_IB_NM)) = au_ecm_pac_binv*(AU_IB_NM_TARGET(-1) - log(AU_IB_NM(-1))) + L1 + L2 + pe_ibnm_o
+ GN*diff(AU_IB_NM_O(-1)) + au_binv_hat_w*pe_ibhat + AU_DF_G*au_binv_df + au_binv_kacc*AU_Q_GAP(-1) + res`; EC 0.07 (calibrated R250),
L1 0.33, L2 0.11, au_binv_df 0.7762 (calibrated R244), **au_binv_kacc 0** (calibrated R242, `business_inv.m:29`). `AU_Q_GAP = AU_ELS_L -
AU_RKB_GAP*au_theta_kq/au_uc_k_ss - log(AU_KB_NM) - au_q_gap_launch` (L2557; theta_kq 0.82554 = sigma/(1-alpha), ported; launch 0.85162).
PIM (L3276) `AU_KB_NM = (1-au_delta_k)*AU_KB_NM(-1) + AU_IB_NM + res`, au_delta_k 0.0134 (`supply.m:37`, C.delta_k). Measured tail on the
record's LR report (`auspac/probes/lr_neutrality_report.txt`, 124cabfbb2df): eps_i R0 AU_KB_NM -0.105 / -0.029 / -0.012 % at Q100 / Q160
/ Q200 (CONVERGING HDEP); permanent population +1 % R0 0.903 / 0.939 / 0.947 (FAIL HDEP), MCE 0.848 / 0.908 / 0.918 (FAIL HDEP); efficiency
+1 % R0 0.887 / 0.943 / 0.954.

**2. History [stated].** R242 (§1.-857) and R248 (§1.-862): the ported lambda_kacc 0.05 rejected; the estimate -0.0345 (s.e. 0.0147, t -2.35,
t vs 0.05 -5.76) is `sp_k_detrm.txt` spec D7: a HOST term on AU_Q_GAP(-1) (Tobin q: the user cost INSIDE the gap) under the then
specification (EC 0.096, FR-BDF 2019's dYHAT_NM_DEM accelerator, target O + user cost directly, before SP.K4b's composite target).
Row IHK (§1.-1183, R445): `- au_ihk_on*au_ih_k*(log(AU_KH(-1)) - AU_ELS_L(-1) - X_AU_KHREF)` in the dwelling TARGET (L2692), au_ih_k 1.5
CALIBRATED (data -0.083 a quarter, t -0.83, over a speed 0.05-0.08), X_AU_KHREF = realised lag on history / all-off no-shock path on the
projection; a first form against a fixed path failed SEC S3 (+0.39). [preview, today's specification, primary sample, NW t:] AU_Q_GAP(-1)
in the host +0.040 (t +1.12) -- the sign R242 objected to has REVERSED on the current host; at target timing (lag 2) +0.025 (t +0.79) ->
target loading 0.36 (s.e. 0.46); the pure de-trended stock gap at lag 2 -0.058 (t -0.54) -> loading 0.83 (s.e. 1.5). Not identified.

**3. References.** No stock term in FR-BDF 2019 / 2026, ECB-BASE or ECB-MC (section F1.3): they get stock-flow consistency from the
output scale (F3) and from `log(I*/K*)` / `(G^K + delta)` mapping desired capital into investment.

**4. Fix and the long-run algebra [inferred, first-order].** Let x = log K_NM - AU_ELS_L (deviation from its path), u = AU_RKB_GAP/uc_k_ss.
PIM: x_t = lambda*x_{t-1} + (1-lambda)*i_t, lambda = (1-delta)/(1+g) = 0.98117 (delta 0.0134, g = au_g_ib/100 = 0.005537). With the target
`ELS + phi*s_K*x - sigma*u - psi*(x + theta*u)` (phi: F3; psi: F2; theta = 0 is the PURE form, theta > 0 the q form) and log I = target in
the long run:
- `(1 - phi*s_K + psi)*x = -(sigma + psi*theta)*u + w`, w = any long-run wedge of investment over its target.
- **The pure form (theta = 0) scales the long-run user-cost response DOWN by 1/(1+psi)** (psi 1.5 alone: 0.54 -> 0.21); the q form with
  `theta = sigma/(1 - phi*s_K)` leaves it at sigma/(1 - phi*s_K) exactly (theta 0.5366 if phi = 0; 0.8302 if phi = 1, against the ported
  theta_kq 0.8255, 0.6 % off). So the stock term belongs in q form, and the existing AU_Q_GAP is that object for phi = 1.
- Preferred: q form `+ psi*AU_Q_GAP(-1)` in the TARGET, beside F3 (section F3.4). Alternative: pure form (as asked; IHK's object) only if
  the data test lands in case (a) and the principal accepts the elasticity cost. Host form (DEV_SET `au_binv_kacc=EC*psi`, no patch) is a
  cross-check only (a level term in a growth equation; not PAC-consistent in the SP.K4b sense).
- No-shock path: moves in Tier D (constant references); landing form gap form as IHK: `apply_review_rows.m` row with gate `au_inv_k_on`,
  `au_binv_k` CALIBRATED or estimated per the rule, X_AU_KBREF (pure) or X_AU_QREF (q: the realised AU_Q_GAP a quarter earlier) filled on
  history and from the all-terms-off no-shock path in `auspac_baseline.m` (copy `tools/apply_IHK.py`'s three insertions). No re-estimation.

**5. Tier D.** `dev_patch_inv_f2.py`. ENV `INV_F2_FORM` pure|q, `INV_F2_PSI` (default 1), `INV_F2_REF` (pure; default the dbase's last
log K - ELS, -0.86832, row 133 = 2026Q2, the same quarter as au_q_gap_launch: control below), `INV_F2_THETA` (q; rewrites au_theta_kq and
re-centres au_q_gap_launch). The patch asserts au_binv_kacc == 0 (no double stock term). READ: the R0 LR mini rows AU_KB_NM / AU_IB / AU_K /
AU_YER on eps_i, eps_pop_bar_B, eps_eff_bar (Q100/Q160/Q200 against the record above); business investment path on eps_i (DEV_PATHS:
after the trough it should cross above zero by about Q20-40 while the stock rebuilds, as dwellings did under IHK, +0.11 % around year 15).
Expected [inferred, reduced system]: the stock's slow root 0.981 -> 0.951 (psi 1, pure, alone) / 0.919 complex (psi 1.5 alone: an
oscillation) / 0.964 (psi 1 with F3). **Reject** a psi if: the eps_i business-investment path changes sign more than once to Q80; the
LR AU_KB_NM rows do not move toward their requirement (0 on eps_i, 1 on the supply arms) at Q200; or a class sign is lost.

**6. Data (deliver: `tools/a3/inv_stock_t0.m`, PART 1-2).** The host in the block's frame (CWD auspac/blocks, `../data/dbase_updated.mat`,
rows from 1995Q1+5, the 2020Q1-2021Q4 quarters out in the primary sample, NW(4) t), at the RECORD's coefficients and h (parsed from the
joint's pe lines, valued from the compiled object; controls C-T, C-O, C-D, C-PE, C-H, C-R; the preview reproduces C-H to 5.6e-17 and
C-R to 0). Rule (in the script, before results): pure form on the de-trended stock gap at lag 2: (a) b < 0, t <= -1.96 estimated, psi =
-b/EC; (b) b < 0, |t| < 1.96 not identified, calibration admissible only on row IHK's precedent and only in q form beside F3;
(c) b >= 0, t < 1.96 not built alone; (d) b > 0, t >= 1.96 closed by measurement. The q form (the record's AU_Q_GAP at lag 2) on the same
four cases with the sign reversed. [preview: pure case (b); q case (b), loading 0.36.]

**7. Risks.** LR rows (supply arms) move by design; an oscillating stock at large psi without F3; SEC S3 (sector responses to a global
efficiency rise 0.85..1.15: the stock term is measured against AU_ELS_L, so a supply rise does not hold the stock back, unlike IHK's
first form) [inferred]; W3e: the stock mode enters AU_IB_NM's target (faster than now, so lower risk).

## F3. The target scales on trend labour, which carries no capital

**1. Finding [stated].** `AU_IB_NM_O = res + au_binv_tar_const + au_binv_scale*AU_ELS_L(-1)` (L2548; scale 1 imposed; block
`business_inv.mod:485`). Market potential `AU_QN_NM_L` (L3288) = ELS' + gamma + CES(log AU_KB_NM - ELS' - au_ces_kl0_nm) + WDR capacity
leg, with ELS' = ELS + au_gm_on*(market-heads share gap); alpha 0.35, sigma 0.5366, kl0 -0.85061. Launch capital share
s_K = alpha*e^{rz}/(1-alpha+alpha*e^{rz}) = 0.3535 (z -0.0177) [stated: computed by the F3 patch from the dbase].

**2. History [stated].** §1.-77 (2026-08-20, `business_inv.mod:460-482`): AU_YSTAR_L (WHOLE-economy, capital incl. dwellings) as the
scale, in LEVELS, destabilised the baseline (BI/GDP twice its launch value by Q128, 13x by Q520) for want of an I/K restriction; AUSPAC
took AU_ELS_L. The June ll-model scoping (`research/comparators/INVESTMENT_EQ_SCOPING_AUSPAC_VS_FRBDF_ECBBASE_2026-06-23.md`): capital-
inclusive potential gave capital +1.32 % after +1 % TFP because a 0.22 investment-over-target wedge was multiplied by 1/(1-alpha).
Row KD (§1.-1173) built the deviation-form device (`AU_KDEEP = AU_YSTAR_L - AU_ELS_L - X_AU_KDREF`, L2761). SP.K6 (F1.2) tested actual
output, not capital-inclusive potential. Disclosure 42: "the target scales on trend labour supply". A2 report: long-run elasticity 0.54
against sigma/(1-alpha) 0.83.

**3. References.** Section F1.3: FR-BDF `q` (actual value added, which carries capital through the production function); ECB-BASE /
ECB-MC `Y` (actual GDP) with K/Y pinned by S^K and UC. Unit scale on output in all four.

**4. Fix and algebra [inferred].** Preferred: `AU_IB_NM_O += phi*(CESK(-1) - ref)`, CESK = AU_QN_NM_L's CES term on AU_KB_NM (INV_F3_OBJ=k),
phi = 1 (theory / references). Long run (F2.4's equation with psi = 0): x responds to the user cost by sigma/(1 - s_K) = 0.830 (record
0.537) -- finding 3's target; any long-run wedge w is multiplied by 1/(1 - s_K) = 1.55 (the June scoping's mechanism; the record's HY
efficiency row AU_IB +1.04 would show it). Stability: the stock's slow root (quasi-static `1 - (1-lambda)*(1 - phi*s_K + psi)`)
0.981 -> **0.988** (half-life 36 -> 57 q); a reduced 5-state system with the host's EC 0.07, L1 0.33, L2 0.11 (no PAC expectation, no
accelerator, no GE) gives 0.9885 [inferred arithmetic, not a model run]: stable (needs 1 - phi*s_K + psi > 0) but SLOWER. **So F3 alone
worsens finding 2.** With F2's q form: phi 1, psi 0.35 restores the record's 0.981; psi 1 gives 0.964 (half-life about 19 q); psi 1.5
0.944; all real; the wedge multiplier 1/(1 - s_K + psi) = 1.0 / 0.61 / 0.47; the user-cost elasticity stays 0.83 (theta_kq). The pure
form with F3 gives 0.25 (psi 1.5): it undoes F3. **Recommended combination: F3 (phi 1) + F2 q form (psi between 0.35 and 1; the data's
point 0.36 [preview]), F1 tested separately and then on top.**
Alternatives: INV_F3_OBJ=qn (`AU_QN_NM_L(-1) - AU_ELS_L(-1)`: adds the world-demand capacity leg and the market-heads leg to the scale;
read eps_wdr, whose record signs are wrong: GDP -0.038, BI -0.114 against bands +0.105..0.21 and +0.165..0.55); INV_F3_SITE=TARGET
(invisible to the R0 expectation, IHK-style) against O (the brief's site: the expectation's diff(AU_IB_NM_O(-1)) and the GN term see it).
- No-shock path moves in Tier D (constant reference -0.0062298 for k, -2.50978 for qn); landing form: gap form as row KD, a state
  `AU_KNM_DEEP = CESK - X_AU_KNMREF` (realised on history, all-terms-off no-shock path on the projection), gate `au_inv_kn_on`, in
  `apply_review_rows.m` + `auspac_baseline.m`; no re-estimation (the term is zero on history).

**5. Tier D.** `dev_patch_inv_f3.py`. ENV `INV_F3_PHI` (default 1), `INV_F3_OBJ` k|qn, `INV_F3_SITE` O|TARGET, `INV_F3_REF`. READ: R0 LR
mini AU_KB_NM / AU_IB / AU_K / AU_YER on eps_eff_bar, eps_pop_bar_B, eps_tot_perm, eps_pibar_perm, eps_i; business investment on all six
class shocks (R0 and MCE). Expected [inferred]: eps_i stock tail LONGER (Q200 -0.012 -> roughly -0.03 to -0.04); supply arms: the same long run,
slower stock (Q200 rows further from 1), AU_IB above 1 longer; eps_tot_perm larger investment. **Reject** F3 alone if a NEW LR FAIL row
appears or a class sign is lost; F3 is not meant to land without F2 (q). The algebra test (workspace, after the dev run, CWD
`$AUSPAC_DEV_WS/auspac/model`, the variant's joint is left there; the `irf_vars` line in section 6, a held user-cost residual): d log K / d(RKB/uc_k_ss) at Q400 against the record's; predicted
ratio 1.55 (F3) and 1.55 (F3 + F2q) and 1/(1+psi) (F2 pure alone). **Reject the algebra (and stop before landing) if the F3 ratio is
outside 1.3..1.8** -- then the model's long run is not what this spec assumes.

**6. Data.** `inv_stock_t0.m` PART 4: free loading on CESK at lag 2; rule: phi imposed at 1 unless significantly negative. PART 5: the
combinations' fit at the record's speeds. [preview: free phi 1.7 (s.e. 3.3, t vs 1 +0.2); BIC change F3 -0.07, F3+F2q 0.35 -0.27,
F3+F2q 1 +0.56, F3+F2q 1.5 +2.22: the data prefer psi <= 1, weakly.]

**7. Risks.** LR rows (wedges x1.55 with F3 alone); W3e (AU_IB_NM's target inherits the stock mode: 0.988 alone is under 0.99288 but
close; with F2q 0.96-0.98); D3 signs on eps_pQ_nm / eps_s through the investment path; SEC S3 (the target now reads the stock).

## 6. Commands (Tier D; one MATLAB at a time; ~4-5 min each with DEV_MCE=1 plus the R0 LR mini)

```
cd /Users/davidstephan/Documents/AUSPAC && source auspac/aux/auspac_env.sh   # AUSPAC_MATLAB, AUSPAC_DYNARE
T=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/close_out_2026-11-13/tools/a3
E=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/close_out_2026-11-13/evidence/a3; mkdir -p $E
C=eps_i,eps_g,eps_c,eps_eff_bar,eps_tot_perm,eps_wdr,eps_pop_bar,eps_s
LR=eps_i,eps_pop_bar_B,eps_eff_bar,eps_tot_perm,eps_pibar_perm
X="DEV_MCE=1 DEV_PATCH=$T/dev_patch_inv.py DEV_CERTS=$C DEV_LR_ARMS=$LR"
# 0 null control (expect 0 sign / 0 move):
env ${=X} INV_F1_W=0 INV_F2_PSI=0 INV_F3_PHI=0 DEV_PATHS=$E/INV0_paths.txt zsh auspac/run_dev.sh INV0
# F1: both hats, own smoothing; then ib only, ih only, unsmoothed, state
env ${=X} INV_PATCHES=f1 DEV_PATHS=$E/INVF1_paths.txt zsh auspac/run_dev.sh INVF1
env ${=X} INV_PATCHES=f1 INV_F1_LAWS=ib zsh auspac/run_dev.sh INVF1ib
env ${=X} INV_PATCHES=f1 INV_F1_LAWS=ih zsh auspac/run_dev.sh INVF1ih
env ${=X} INV_PATCHES=f1 INV_F1_S=0 zsh auspac/run_dev.sh INVF1qd
env ${=X} INV_PATCHES=f1 INV_F1_LAWS=state zsh auspac/run_dev.sh INVF1st
# F2 alone: pure psi 1 (as asked), q psi 1 at theta = sigma
env ${=X} INV_PATCHES=f2 INV_F2_PSI=1 DEV_PATHS=$E/INVF2_paths.txt zsh auspac/run_dev.sh INVF2p1
env ${=X} INV_PATCHES=f2 INV_F2_FORM=q INV_F2_PSI=1 INV_F2_THETA=0.5366 zsh auspac/run_dev.sh INVF2q1
# F3 alone, then the recommended combination at psi 0.35 and 1 (theta_kq as is)
env ${=X} INV_PATCHES=f3 zsh auspac/run_dev.sh INVF3
env ${=X} INV_PATCHES=f2,f3 INV_F2_FORM=q INV_F2_PSI=0.35 zsh auspac/run_dev.sh INVF23a
env ${=X} INV_PATCHES=f2,f3 INV_F2_FORM=q INV_F2_PSI=1 DEV_PATHS=$E/INVF23_paths.txt zsh auspac/run_dev.sh INVF23b
# all three
env ${=X} INV_PATCHES=f1,f2,f3 INV_F2_FORM=q INV_F2_PSI=1 zsh auspac/run_dev.sh INVALL
# the data test (before or beside the dev runs; MATLAB-only, about a minute)
cd auspac/blocks && $AUSPAC_MATLAB -batch "addpath('$T'); inv_stock_t0"
# the F3 algebra check, after a dev run (the variant's joint is left in the workspace); repeat after INV0 / INVF3 / INVF23b / INVF2p1
cd ${AUSPAC_DEV_WS:-$HOME/AUSPAC_devws}/auspac/model && IV_EXO=res_AU_RKB_GAP:0.01 IV_HOLD=1 IV_T=400 IV_TAG=INVF3 \
  IV_VARS=log:AU_KB_NM,AU_RKB_GAP,log:AU_YER IV_OUT=$E/INVF3_uc_hold.txt $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$T/..'); irf_vars"
```
`INV_F1_S=<number>` needs `AUSPAC_SCRATCH_ZERO_FILL=1` (new states, CO2's precedent). DEV_SET cannot set the `inv_*` parameters (it runs
before the patch); sweep them by environment, one run each. The order f1, f2, f3 does not matter (different lines; the wrapper applies
them in that order). Each tier-D result is NOT scoreable: any candidate then goes to a workspace PF run (W2, W3e, roots) and SEC S3
before a screen.

## 7. Validation of the patches (run on copies of the live joint; scratch `.../scratchpad/a3_INV/`)

All exit 0; anchors asserted once; a second application refuses (exit 1); `INV_F1_LAWS=state` with `INV_F1_W=0.5` refuses (exit 1);
every changed line has balanced parentheses. Lines changed: f1 both 4, f1 ib qd 3, f1 ih s=0.5 w=0.5 9, f1 state 3, f1 both s=0.6 14,
f2 pure 5, f2 q (theta 0.5366) 5, f3 k 5, f3 qn TARGET 5, all three 12, null 14. Control: the q form's re-centring at theta_kq
reproduces the joint's au_q_gap_launch 0.8516215805261194 exactly (same launch row 133), so the references sit on the block's quarter.
Diff of the combined run (`INV_PATCHES=f1,f2,f3 INV_F2_FORM=q`), parameter declarations omitted:
```
> inv_f1_w = 1.0;   > inv_f2_psi = 1.0;   > inv_f3_phi = 1.0;   > inv_f3_ref = -0.006229790676548058;
< AU_IB_NM_O =  res_AU_IB_NM_O+au_binv_tar_const+au_binv_scale*AU_ELS_L(-1);
> AU_IB_NM_O =  res_AU_IB_NM_O+au_binv_tar_const+au_binv_scale*AU_ELS_L(-1)+inv_f3_phi*(au_ces_sigma/(au_ces_sigma-1)*log(1-au_ces_alpha
    +au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_KB_NM(-1))-AU_ELS_L(-1)-au_ces_kl0_nm)))-inv_f3_ref);
< AU_IB_NM_TARGET =  AU_IB_NM_O+AU_IB_NM_HAT*au_binv_hat_w;
> AU_IB_NM_TARGET =  AU_IB_NM_O+AU_IB_NM_HAT*au_binv_hat_w+inv_f2_psi*AU_Q_GAP(-1);
< AU_IB_NM_HAT =  rho_ib_aux_w*AU_IB_NM_HAT(-1)+(1-rho_ib_aux_w)*(AU_YHAT_NM(-1)+AU_RKB_GAP(-1)*sigma_nm_w)+res_b_ibhat;
> AU_IB_NM_HAT =  rho_ib_aux_w*AU_IB_NM_HAT(-1)+(1-rho_ib_aux_w)*((1-inv_f1_w)*AU_YHAT_NM(-1)+inv_f1_w*AU_YHAT_NM_DEM(-1)/au_w_qn_nm
    +AU_RKB_GAP(-1)*sigma_nm_w)+res_b_ibhat;
> AU_IH_HAT =  ...+((1-inv_f1_w)*AU_YHAT_NM(-1)+inv_f1_w*AU_YHAT_NM_DEM(-1)/au_w_qn_nm)*(bc_w_qn_nm+bc_w_qn_ag)+...   (one term swapped)
```
Other forms: pure `AU_IB_NM_TARGET = ... -inv_f2_psi*(log(AU_KB_NM(-1))-AU_ELS_L(-1)-inv_f2_ref)` (ref -0.86832352531321); unsmoothed
`... +inv_f1_w*(AU_YHAT_NM_DEM(-1)-rho_ib_aux_w*AU_YHAT_NM_DEM(-2))/au_w_qn_nm+res_b_ibhat`; state `AU_YHAT_NM = inv_f1_w*AU_YHAT_NM_DEM/
au_w_qn_nm+(1-inv_f1_w)*(...the old law...)+AU_EPS_Q`; qn `... +inv_f3_phi*(AU_QN_NM_L(-1)-AU_ELS_L(-1)-inv_f3_ref)`. Not verified:
Dynare preprocessing of the patched joints (no MATLAB here); the main session's first dev run is that check.

## 8. Summary (15 lines)

1. F1: the business and dwelling hats read the level market gap AU_YHAT_NM_DEM/au_w_qn_nm in place of the growth filter AU_YHAT_NM.
2. F1 patch `dev_patch_inv_f1.py` (INV_F1_LAWS both|ib|ih|state, INV_F1_W, INV_F1_S own|0|s); run `INV_PATCHES=f1 ... run_dev.sh INVF1`.
3. F1 rule: reject on a lost class sign or a weaker eps_i investment fall; before landing, W3e witness <= 3e-3 and roots <= 0.99288.
4. F1 history: SP.K6 put the UNSMOOTHED AGGREGATE gap at unit loading in AU_IB_NM_O and broke W3e's witness (1.26-1.34e-2 vs 1e-2).
5. F1 landing: gap form on (G - AU_YHAT_NM) with X_AU_GNMREF; the companion keeps the old object (disclose) unless 'state' (R355).
6. F2: a stock term in the TARGET; the PURE form scales the long-run user-cost response down by 1/(1+psi); the q form does not.
7. F2 patch `dev_patch_inv_f2.py` (INV_F2_FORM pure|q, INV_F2_PSI, INV_F2_THETA); run `INV_PATCHES=f2 ... run_dev.sh INVF2p1`.
8. F2 data: `inv_stock_t0.m` PART 1; pure rule (a) t <= -1.96 estimate / (b) calibrate only q-form beside F3 / (c),(d) not built.
9. F2 reject: eps_i investment flips sign more than once to Q80, or LR AU_KB_NM rows do not move toward the requirement.
10. F3: the capital part of market potential (CES on AU_KB_NM) in AU_IB_NM_O, deviation form; elasticity 0.54 -> 0.83.
11. F3 patch `dev_patch_inv_f3.py` (INV_F3_PHI, INV_F3_OBJ k|qn, INV_F3_SITE O|TARGET); rule: phi = 1 unless significantly negative.
12. F3 alone SLOWS the stock (root 0.981 -> 0.988) and multiplies long-run wedges by 1.55: not to land alone.
13. Recommended: F3 (phi 1) + F2 q form (psi 0.35..1; preview point 0.36), roots 0.98..0.96, elasticity 0.83; then F1 on top.
14. Combined: `INV_PATCHES=f2,f3 INV_F2_FORM=q INV_F2_PSI=1 ... run_dev.sh INVF23b`; null control INV0 first.
15. Algebra check: irf_vars with a held user-cost shock, F3/record elasticity ratio 1.3..1.8, else stop before landing.
