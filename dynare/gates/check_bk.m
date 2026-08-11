% check_bk.m -- Blanchard-Kahn + IRF-sanity gate for the HYBRID au_pac.mod (REGIME=2:
% FINANCIAL MARKETS forward-looking -- pv_i / pv_i_uip / pv_r_lh_gap are forward jumpers,
% the real-side PV objects (pv_yh, pv_u_gap) and ALL PAC blocks stay VAR).
%
% This gate checks the GENERAL BK condition (#explosive == #forward-looking, so it works for the
% HYBRID and for full-MCE alike) PLUS an IRF-MAGNITUDE bound (the bound is load-bearing: it backstops
% a genuinely bad SS/decision-rule). Both forward regimes PASS on the current model and are nearly
% observationally equivalent (the financial jumpers dominate AU transmission): HYBRID (REGIME=2)
% n_exp=3; full-MCE (REGIME=1) n_exp=11 (5 PV roots at 1/discount + 6 PAC roots 1/((1-b0)beta_pac)). (Historical
% dims/IRF figures removed 2026-07-03 Tier-3 -- see check_bk_report.txt for the current pin.)
%
% Run (default = HYBRID):  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk"
% Full-MCE benchmark:      DYN_FLAGS="-DREGIME=1" matlab ... -batch "check_bk"
% VAR (REGIME=0) has its own gate: check_bk_var.m.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS');
if isempty(flags)
    flags = '-DREGIME=2';   % HYBRID: financial markets forward (the usable forward-looking version)
end
clear oo_ M_;          % never grade a stale workspace's results (interactive-session hazard)
ok = true;
try
    eval(['dynare au_pac.mod ' flags ' nograph']);
catch ME
    ok = false; fprintf('[check_bk] dynare threw: %s\n', ME.message);
end

solved = ok && exist('oo_','var') && isfield(oo_,'dr') && isfield(oo_.dr,'ghx') ...
         && ~isempty(oo_.dr.ghx) && all(isfinite(oo_.dr.ghx(:)));

% --- steady-state residual check (load-bearing here: the demote configs set
% options_.steadystate.nocheck=1, so Dynare's own SS verification is OFF for the
% HYBRID — this is its replacement; audit H3 2026-06-10). oo_.dr.ys is
% the SS actually used. tol 1e-6 (the H1 regen made the pv literals SS-exact). ---
maxres = NaN;
if solved
    maxres = assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'check_bk', 'assert', false);
end
ss_ok = solved && (maxres < 1e-6);
n_exp = NaN; maxeig = NaN; nfwd = NaN;
if solved && isfield(oo_.dr,'eigval')
    ev = oo_.dr.eigval; ev = ev(isfinite(ev));
    % tolerance = Dynare's qz_criterium (1e-6), NOT 1e-9: unit-root accumulators inside
    % coupled loops evaluate with O(1e-8) QZ fuzz (e.g. p_Qg_level @1.000000015, T0.6) and
    % are NOT explosive roots; Dynare's own BK count uses the same criterion. (2026-06-11)
    n_exp = sum(abs(ev) > 1 + 1e-6);
    maxeig = max(abs(ev));
end
if isfield(M_,'nsfwrd'), nfwd = M_.nsfwrd; end

% --- 100bp eps_i IRF (matches check_bk_var) ---
yhat_peak = NaN; sgap_peak = NaN; yhat_end = NaN; nfa_peak = NaN; nfa_end = NaN;
yp_early = NaN; nfa_tail_drift = NaN; sgap_path = [];
Wrev = 40; frev = 0.10;
if solved && isfield(oo_,'irfs') && isfield(oo_.irfs,'yhat_au_eps_i')
    stdv = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'), strcmp(M_.exo_names,'eps_i')));
    sc = 0.25/stdv;   % 1-std IRF -> 100bp
    yv = oo_.irfs.yhat_au_eps_i*sc*100; [~,yq]=max(abs(yv)); yhat_peak=yv(yq); yhat_end=yv(end);
    yp_early = max(abs(yv(1:min(Wrev,numel(yv)))));
    sv = oo_.irfs.s_gap_eps_i*sc*100;   [~,sq]=max(abs(sv)); sgap_peak=sv(sq);
    sgap_path = sv;   % kept whole: the FX legs below need both phases, not just the peak
    % NOMINAL-BLOCK bound (added 2026-06-22, D6): pi_*/i_* are PERCENT-class (percent/quarter)
    % -> scale x sc ONLY (no x100). The yhat/s_gap gate bounds the REAL/FX block but is blind to
    % the price/wage block; the D6 belief restore over-amplified the backward-regime nominal
    % response ~10x (CPI -0.03->-0.29 %/q, wage -0.08->-1.00 %/q, wage cumPL -1%->-35%) while
    % yhat barely moved -> a defect the old gate sailed past. Bound peak quarterly CPI + wage.
    pi_au_peak = NaN; pi_w_peak = NaN;
    if isfield(oo_.irfs,'pi_au_eps_i'), pv=oo_.irfs.pi_au_eps_i*sc; [~,pq]=max(abs(pv)); pi_au_peak=pv(pq); end
    if isfield(oo_.irfs,'pi_w_eps_i'),  wv=oo_.irfs.pi_w_eps_i*sc;  [~,wq]=max(abs(wv)); pi_w_peak=wv(wq); end
    if isfield(oo_.irfs,'nfa_gdp_eps_i')
        % UNITS FIX (2026-07-03, deep-review M4): nfa_gdp is now uniformly PERCENT-class (pp of GDP)
        % after the tb_gap/reval x100 bridges in au_pac.mod -> scale by sc ONLY (no x100), like pi_*.
        nv = oo_.irfs.nfa_gdp_eps_i*sc; [~,nq]=max(abs(nv)); nfa_peak=nv(nq); nfa_end=nv(end);
        nfa_tail_drift = abs(nv(end) - nv(max(1,end-8)));   % nfa is I(1): test CONVERGENCE, not reversion
    end
end

% --- gate predicates ---
bk_ok   = solved && (n_exp == nfwd);                          % general BK: #explosive == #jumpers
% ============================================================================================
% THE EIGENVALUE CHECK WAS SPLIT INTO TWO SEPARATE JOBS (2026-08-04, adjudicated by the principal
% on the evidence in research/gdp_identity_closure_2026-08-04/ROOT_DISPLACEMENT_RULING.md).
%
% WHAT WAS WRONG. A single derived band, eig_band = max(1./disc)*(1+eps_hr), was doing two
% unrelated jobs at once:
%   (J1) DETERMINACY -- is the model saddle-path stable?
%   (J2) DRIFT DETECTION -- did a change move the jumper root when it should not have?
% J1 was already covered, separately and better, by bk_ok (#explosive == #jumpers), which this
% file's own comment has always called "the real determinacy test". So the band added nothing to
% J1 while its tightness was the whole of its value for J2 -- and every adjudicated structural
% change ate into that tightness, forcing eps_hr up 1e-3 -> 1.5e-3 -> 1.9e-3 within a single day.
% A tripwire that must be loosened every time it fires stops being a tripwire.
%
% MEASURED, not assumed: determinacy holds far beyond any root this model has ever produced.
% RE-MEASURED 2026-08-07 at the current vintage (gates/determinacy_boundary_report.txt --
% TRACKED, stamped with the .mod sha1, regenerated by
% research/determinacy_boundary_2026-08-07/measure_det_boundary.m): the export-content ray was
% overdriven to lambda=512 with n_exp == nsfwrd HOLDING at every point, reaching
% max|eig| = 1.2075 (+10.8% of level). The boundary is BEYOND that; 1.2075 is the
% verified-determinate point. This supersedes the 2026-08-04 figure 1.1183, which (a) was a
% lambda=64 still-HOLDS stop, i.e. a lower bound mislabelled as a boundary, and (b) lived
% solely in the untracked ROOT_DISPLACEMENT_RULING.md. Both provenance defects recorded at
% register §1.-7 are hereby fixed: the number now has a tracked home and a re-run recipe.
% ⚠ Standing caveat (in the report itself too): this is a ONE-RAY probe. It verifies
% determinacy AT the swept points; a different perturbation direction could in principle break
% earlier. bk_ok remains the gate; the margin line below is advisory context, and the
% DET_BOUNDARY constant should follow the tracked report whenever it is re-measured.
%
% WHAT REPLACES IT.
%   (J1) bk_ok, UNCHANGED below. Plus irf_ok, which catches any blow-up that somehow kept the
%        explosive count intact (|yhat|<2%, |s_gap|<5%). No separate ceiling is needed and none is
%        imposed -- adding one back would recreate exactly the conflation this split removes.
%   (J2) drift_ok, a TWO-SIDED tripwire against a PINNED MEASURED root, below.
%
% WHY TWO-SIDED. The old band was one-sided (maxeig <= band), so a root moving DOWN was invisible.
% That is a real blind spot: this programme has produced two downward displacements that were
% structurally meaningful (the iad content split at -1e-6, and the Stage F channel at -0.000142
% once its RER content was severed). An unexplained fall in the jumper root is the same kind of
% evidence as an unexplained rise, and is now caught.
%
% THE TOLERANCE IS DELIBERATELY TIGHTER THAN ANY REAL CHANGE. Run-to-run reproduction at a fixed
% model is exact to 9 decimals (measured repeatedly 2026-08-04), so EIG_DRIFT_TOL = 1e-5 relative
% is ~1e4 x the numerical noise and BELOW every structural displacement measured to date
% (+0.0057% consumption split, +0.0532% export split, +0.0625% import substitution). That is the
% intent: any adjudicated change FIRES this gate and must be RE-PINNED DELIBERATELY, with the new
% measurement recorded in the history below. It is the check_weight_closure.py (h)/(j) hash idiom
% and the sd_gap_decomp.m M1 control idiom, applied to the jumper root.
%
% HOW TO RE-PIN (the whole procedure):
%   1. Run the gate; it FAILS and prints the measured max|eig| and the pinned value.
%   2. Satisfy yourself the displacement is INTENDED and that bk_ok still passes (determinacy is
%      the thing that actually matters; drift_ok is a notification, not a veto).
%   3. Paste the measured value into EIG_PIN below WITH a one-line note saying what moved it.
%   Never widen EIG_DRIFT_TOL to make a change fit -- that is the failure mode this replaced.
%
% PIN HISTORY (each value measured at the model stated, never inferred):
%   REGIME=2 HYBRID   1.088646  -- 2026-08-04, post Stage A + consumption VA split + iad import
%                                  split + Stage E. Export split and Stage F both DISABLED.
%   REGIME=2 HYBRID   1.089898  -- 2026-08-04, EXPORT CONTENT SPLIT (au_pac.mod m_xres/n_xres) and
%                                  STAGE F IMPORT SUBSTITUTION (phi_msub=1) both LANDED, on the
%                                  discharged §1.-4 adjudication. Displacement +0.001251 = +0.1150%
%                                  of level. MEASURED per-edge and jointly on one compile
%                                  (research/gdp_identity_closure_2026-08-04/
%                                  combined_displacement_probe.txt): export split alone +0.000579
%                                  (+0.0532%), import substitution alone +0.000681 (+0.0625%), sum
%                                  of parts +0.001260, measured combined +0.001251 -- a cross-term
%                                  of -8.3e-06, i.e. -0.66% of the sum, so the two are very
%                                  slightly SUB-additive. Re-measured rather than extrapolated
%                                  because the earlier ~3% cross-terms were taken at the
%                                  pre-Stage-E model. bk_ok holds throughout (n_exp==nsfwrd==3),
%                                  which is what determinacy actually requires; the ruling's
%                                  determinacy margin runs to 1.1183, so this consumes ~4% of it. [superseded 2026-08-07: verified point now 1.2075]
%   REGIME=2 HYBRID   1.089873  -- 2026-08-04, the EXPORT IDENTITY CALIBRATION: eta_xm 1.0 ->
%                                  1.2235, chi_iad_x 1 -> 0.744662 (mu_iad_x/mu_iad_e_x trimmed by
%                                  the same factor), q_iad_xnr 1 -> 1.705474. Displacement
%                                  -2.34e-05 relative = -0.0023% of level, i.e. DOWNWARD and ~50x
%                                  smaller than the export split's. Adjudicated: bk_ok holds
%                                  (n_exp == nsfwrd == 3) and the move is toward, not away from,
%                                  the analytic 1/beta_uip root. Worth noting the tripwire earned
%                                  its keep here -- the OLD one-sided band (maxeig <= ceiling)
%                                  would have been silent on a downward move of any size.
%   REGIME=2 HYBRID   1.089948  -- 2026-08-04, STAGE H (rent consumption = dwellings VA, chi_csup=1)
%                                  + STAGE I (three-way export content and the agriculture supply
%                                  channel, chi_xag=1). Displacement +6.88e-05 relative = +0.0069%
%                                  of level. Adjudicated: bk_ok holds (n_exp == nsfwrd == 3), and
%                                  the size is as the ROOT_DISPLACEMENT_RULING.md §3 rule predicts
%                                  -- Stage H reads yhat_dw_gap (no FX content, cheap) while Stage
%                                  I adds a new driver to dln_x, which IS exchange-rate coupled, so
%                                  the cost is an order of magnitude above Stage G's zero and an
%                                  order below the export split's +0.0532%.
%   REGIME=2 HYBRID   1.089919  -- 2026-08-04, STAGE J (mining capex routed as an ordinary
%                                  capital-goods dollar on both sides, chi_mcapex=1) + STAGE K
%                                  (dwelling investment given its own I-O content, m_ih/n_ih from
%                                  the io_bridge IOIG-3001 carve, chi_iad_ih=1.687709), together
%                                  with the s_m/s_n closure re-derivation both force. Displacement
%                                  -2.63e-05 relative = -0.0026% of level, i.e. DOWNWARD -- the
%                                  same order and the same sign as the export identity calibration
%                                  above, and for the same reason: neither stage adds a driver to
%                                  an FX-coupled equation. Stage J moves a VA-content coefficient
%                                  and an iad weight; Stage K moves two content literals and one
%                                  iad weight. Per ROOT_DISPLACEMENT_RULING.md §3 the expensive
%                                  edges are the ones that re-load dln_x (exchange-rate driven,
%                                  s_gap is the jumper's own state), and neither of these does.
%                                  Adjudicated: bk_ok holds (n_exp == nsfwrd == 3).
%   REGIME=1 full-MCE 2.216602  -- 2026-08-04, Stages J + K (see the HYBRID entry above).
%                                  Displacement -1.09e-05 relative = -0.0011% of level, DOWNWARD.
%                                  ⚠ RECORDED AS A CHANGE OF CHARACTER, not just a new number: the
%                                  note below says this root "has been materially insensitive to
%                                  every demand-side change measured in this programme (every Stage
%                                  moved it by <= 1e-6)", and that is no longer true -- this move is
%                                  ~20x larger. The reason is that Stages J/K move the CLOSURE
%                                  scalars s_m/s_n, so every m_*/n_* content moves at once, and
%                                  under REGIME=1 the PAC blocks are forward jumpers whose targets
%                                  read the demand accumulators. Earlier stages moved one leg at a
%                                  time. bk_ok holds (n_exp == nsfwrd == 11) and the analytic PAC
%                                  root 1/(beta_pac*(1-b0_n)) ~ 2.0548 is unmoved, so this is
%                                  adjudicated as intended; the sentence below is left standing as
%                                  the record of what was true when written.
%   REGIME=1 full-MCE 2.216626  -- earlier same day. The full-MCE root is the PAC jumper
%                                  1/(beta_pac*(1-b0_n)), analytically ~2.0548; it has been
%                                  materially insensitive to every demand-side change measured in
%                                  this programme (every Stage moved it by <= 1e-6).
%   REGIME=2 HYBRID   1.090201  -- 2026-08-05, STAGE R: the c_hat income-base renormalisation
%                                  (divide by s_inc_dom, the steady-state domestic-income share).
%                                  Displacement +3.80e-05 absolute = +0.0035% of level, i.e. 9.3%
%                                  of the 0.041% §1.-4 band. ADJUDICATED: bk_ok held throughout
%                                  (n_exp == nsfwrd == 3); c_hat feeds diff(ln_c_level), the largest
%                                  demand accumulator, so a displacement an order above Stage P's
%                                  -4.6e-06 is expected and is still 6x below PHASE 1's +2.44e-04.
%   REGIME=2 HYBRID   1.090163  -- 2026-08-04, PHASE 1: the I-O bridge basis rewrite (Table 5/
%                                  Table 3 numerator/denominator instead of Table 7-on-Table 2)
%                                  PLUS the leg-carve fix (m_ib repointed to BUSINESS GFCF and the
%                                  gi legs given their own m_gi/n_gi). Displacement +2.44e-04
%                                  absolute = +0.0224% of level -- an ORDER OF MAGNITUDE above any
%                                  single Stage, and expected: this is the first change that moves
%                                  EVERY demand-accumulator coefficient at once (s_m 0.985389 ->
%                                  1.004045, s_n 1.245148 -> 1.270867) AND rewrites a leg's
%                                  structure, and the accumulator is FX-coupled through both the
%                                  Stage F import-substitution term and the export split.
%                                  ADJUDICATED: bk_ok holds (n_exp == nsfwrd == 3), which is what
%                                  determinacy requires; the ROOT_DISPLACEMENT_RULING §4 margin
%                                  runs to 1.1183, so this consumes ~4.3% of it (was ~4.1%). [superseded 2026-08-07: verified point now 1.2075]
%                                  The substantive tests are check_weight_closure (a)/(b), which
%                                  PASS at 1e-13 on the re-derived scalars.
%                                  ⚠ Note the two regimes moved in OPPOSITE directions: R1 drifted
%                                  -5.86e-06 (inside tolerance, no re-pin) while R2 went up. That
%                                  is consistent with the R1 root being the PAC jumper and the R2
%                                  root the UIP/term-structure jumper -- they are different objects
%                                  and there is no reason for them to co-move.
% 2026-08-07 v2 re-pin: R2 1.090201 -> 1.090222 (+1.95e-05 rel), moved by the iad x-leg LEVEL
%                                  re-derivation (chi_iad_x 0.7447 -> 0.5309, q_iad_xnr 1.7055 -> 1.5829,
%                                  q_iad_xag precision fix; register §1.-17). The two-basis/O-CAP adoption
%                                  earlier the same day measured +1.5e-06 and needed no re-pin; this one is
%                                  a genuine calibration change and fired the tripwire as designed. R1
%                                  unchanged (drift -5.75e-06, inside tol).
% 2026-08-07 Package A re-pin: R2 1.090222 -> 1.090239 (+1.57e-05 rel), moved by the iad
%                                  import-basis re-derivation of EVERY leg (register §1.-18: the
%                                  wp1044 French mu literals -> AU I-O import contents; x-leg v2
%                                  need basis -> imp basis; principal's ruling). Same class as the
%                                  v2 re-pin above -- a genuine calibration change, tripwire fired
%                                  as designed, determinacy holds (root at 43.5% of the verified
%                                  1.2075 boundary). R1 measured at the same vintage: 2.216588936,
%                                  drift -5.89e-06 inside tol -- no re-pin, consistent with the R1
%                                  root being the PAC jumper (import-block reweights reach it only
%                                  through the weak NFA channel; see the 2026-08-04 note).
% 2026-08-07 chi_xdd re-pin:      R2 1.090239 -> 1.090256 (+1.54e-05 rel), moved by the PEER-B-residual
%                                  export crowd-out ADOPTION at chi_xdd=1 + the mu_iad_ig own-content
%                                  flip (register §1.-19; principal's ruling: internal consistency over
%                                  data fit). Same class as the two re-pins above -- a genuine wiring/
%                                  calibration change (demand legs now displace resource shipments),
%                                  tripwire fired as designed, determinacy holds (root at 43.5% of the
%                                  verified 1.2075 boundary; boundary re-measured this pass). R1
%                                  re-measured at this vintage -- see the report; re-pinned only if
%                                  outside tol per the standing R1/R2 independence note above.
% 2026-08-07 W1 re-pin:           R2 1.090256 -> 1.090356 (+9.16e-05 rel), moved by the xoth-content
%                                  displacement ADOPTION (chi_xddx=1, the endgame W1 — register §1.-20:
%                                  mining content of non-resource exports drawn from the fixed mining
%                                  pool, displacing x_res through the chi_xdd machinery; gate estimate
%                                  −0.0901 ON the I-O bound). Largest of the four same-day re-pins but
%                                  the same class: a genuine wiring change to the export block, tripwire
%                                  fired as designed, determinacy holds (root at 40.1% of the re-measured
%                                  1.2253 boundary). R1 re-measured this vintage — see the report.
% 2026-08-08 theta=0 closure re-pin: R2 1.090356 -> 1.091724 (+1.25e-03 rel), R1 2.216602 -> 2.216565
%                                  (-1.4e-05 rel), moved by the theta_dem/theta_dem_nmk = 0 CANDIDATE +
%                                  its closure devices (kappa_xq 0.24 via ln_wdr_cap, theta_rer_com 0.214,
%                                  chi_i10y_pv 4.00 on the i_10y/i_10y_eh split, chi_m_cyc 0.50;
%                                  chi_i10y_u ruled out by the ray attribution) -- the rate-block split is
%                                  a genuine wiring change; tripwire fired as designed, determinacy holds
%                                  at both regimes (research/theta_zero_closure_2026-08-08/DIAG_PV.txt).
% 2026-08-08 P1 income-package re-pin: R2 1.091724 -> 1.092277 (+5.07e-04 rel), moved by the
%                                  household income re-plumbing (cross-model shortlist #1,
%                                  research/cross_model_comparison_2026-08-08/P1_SPEC.md): alpha_c_wb
%                                  wage-bill leg + alpha_tr_tauG transfer-rule bite with the
%                                  w_G_res/tau_G_res exact resource netting + recomposition-form c_hat
%                                  tilts (a_c_y KEPT 1.0 -- trend-absorption; the 0.7613 residual
%                                  variant was rejected by check_bk_var nonmon reversion). bk_ok holds
%                                  (n_exp==nsfwrd==3); R1 pin unmoved within tol.
% 2026-08-08 P2 fiscal-arithmetic re-pin: R2 1.092277 -> 1.091788 (-4.47e-04 rel), moved by the P2
%                                  package (research/cross_model_comparison_2026-08-08/P2_SPEC.md +
%                                  RUN_STATE.md P2 entry): w_G debt identity w/ nominal-growth erosion,
%                                  FR-BDF eq.125 FLOW-form tau_G rule (rho_stab_2=0.1, kappa_debt_fiscal
%                                  removed), kappa_wG_stab=0.25 target-form stock leg, revenue legs, AU
%                                  SS vector, tr_H_fisc Ricardian netting, alpha_tr_tauG=0.05 placeholder.
%                                  bk_ok holds (n_exp==nsfwrd==3); R1 pin unmoved within tol (+8.5e-07).
% 2026-08-09 P5/P6 re-pin: R2 1.091788 -> 1.091634 (-1.41e-04 rel), moved by the P5 adopted writeback
%                                  (alpha_c_wb 0.10 -> 0.18, estimated t_NW=2.27 — research/cross_model_
%                                  comparison_2026-08-08/P5_ADJUDICATION.md) and the P6 Tier-3 batch
%                                  (structural alpha_CIT = uc_k_ss/(1-tau_CIT_ss), cg_k capital-gains
%                                  smoother in uc_k, disciplined pcm_f drift — P6_LEDGER.md).
%                                  bk_ok holds (n_exp==nsfwrd==3); R1 pin unmoved within tol.
% 2026-08-09 XM consumption-alignment re-pin: R2 1.091634447 -> 1.090930852 (-6.45e-04 rel), moved by
%                                  the cross-model consumption package (research/cross_model_comparison_
%                                  2026-08-08/XM_CONSUMPTION_SPEC.md): C1 wealth joined the c_hat
%                                  recomposition (a_c_w now on wealth_gap - yh_inc_agg, completing the
%                                  ECB-MC OCOR adding-up eta_D = 1 - Sum beta_j), C2 transfers added to
%                                  the growth-form rule-of-thumb leg (FR-BDF-update eq.35 W_H + TG_H),
%                                  C3 a_c_pv = 1 makes the target's income-ratio layer read PERMANENT
%                                  income (pv_yh, live for the first time). The root moved DOWN -- away
%                                  from the boundary -- because C1 removes the free 0.119 wealth loading
%                                  on balanced income moves and C3 replaces a unit contemporaneous
%                                  loading with a discounted PV. bk_ok holds (n_exp==nsfwrd==3; root at
%                                  44.5% of the verified 1.2311 boundary); R1 measured 2.216575230,
%                                  drift +4.62e-06 inside tol -- no re-pin.
% 2026-08-09 XM-C4 adding-up re-pin: R2 1.090930852 -> 1.090770220 (-1.47e-04 rel), moved by the OCOR
%                                  propensities being raised to the family's own ordering with
%                                  eta_L+eta_T+eta_P+eta_D = 1 exactly (beta_cl 0.0716 -> 0.5135,
%                                  beta_ct 0.0477 -> 0.2735, beta_cp 0 -> 0.0937, a_c_w held at AU's
%                                  0.1193; ECB-MC Table 1 DE / ECB-BASE Table D.1 relative weights).
%                                  Root moved DOWN again -- in the recomposition form a bigger tilt
%                                  coefficient prices RECOMPOSITIONS, not the level, so it damps rather
%                                  than amplifies. bk_ok holds (n_exp==nsfwrd==3); full-MCE CPI headroom
%                                  IMPROVED (-0.1491 -> -0.1422 %/q against the 0.15 bound). R1 measured
%                                  2.216575160, drift +4.58e-06 inside tol -- no re-pin.
% 2026-08-09 XM follow-up re-pin: R2 1.090770220 -> 1.090895348 (+1.15e-04 rel), R1 2.216565 ->
%                                  2.216539019 (-1.17e-05 rel — first R1 re-pin since the theta closure;
%                                  it moved because XM-C5 changes the PAC block's own feedback, which is
%                                  where the R1 jumper lives). Moved by the consumption follow-up program
%                                  (research/consumption_followup_2026-08-09/): XM-C5 retiring the level-gap
%                                  hand-to-mouth legs (b_HtM/b_HtM_tr/b_HtM_pr -> 0), XM-P4 the ECB-MC
%                                  stock-flow wealth accumulation (theta_fw/s_fw/kappa_ihq), and
%                                  alpha_tr_tauG restored 0.05 -> 0.40. bk_ok holds in BOTH forward regimes
%                                  (n_exp==nsfwrd==3 and ==11); root at 44.5% of the verified 1.2311 boundary.
% 2026-08-09 XM housing re-pin: R2 1.090895348 -> 1.090871168 (-2.22e-05 rel), R1 2.216539019 ->
%                                  2.221156931 (+2.08e-03 rel — the LARGEST R1 displacement recorded,
%                                  and expected: XM-H1/H3 change the housing PAC block's own target
%                                  composition, and the R1 jumper set is 5 PV roots + 6 PAC roots).
%                                  Moved by the dwelling-investment package (research/
%                                  dwelling_investment_comparison_2026-08-09/COMPARISON.md): H1 routes
%                                  the rate channel through uc_h_gap (mortgage rate + adaptive capital
%                                  gain + property tax) retiring the bare policy-rate pair; H2 adds the
%                                  hd_gap scarcity leg so supply finally sees the shortage; H3 moves the
%                                  relative-price leg into the TARGET with FR-BDF's 4:1 new/existing
%                                  split and puts the accelerator in CHANGE form. bk_ok holds in both
%                                  forward regimes (n_exp==nsfwrd==3 and ==11); R2 at 44.5% of the
%                                  verified 1.2311 boundary. Note the level-price target did NOT trip
%                                  the near-unit-root hazard that keeps beta_rent_ph at zero.
% 2026-08-09 XM business-investment re-pin: R2 1.090871168 -> 1.090849322 (-2.00e-05 rel); R1
%                                  2.221156931 -> 2.221157629 (+3.14e-07 rel, INSIDE tol, re-pinned
%                                  anyway so the pair is measured at one model). Moved by the
%                                  business-investment package (research/
%                                  business_investment_comparison_2026-08-09/COMPARISON.md): XM-B1
%                                  puts the USER COST inside the lambda_kacc Tobin-q gap at the
%                                  derived theta_kq = sigma_nm/(1-alpha_nm), and its twin XM-B2
%                                  derives a_rKB_uc = 100*(1-rho_rKB_aux)/uc_k_ss = 33.875 (was a
%                                  free 60). Both touch the ib_nm PAC block's own feedback, which is
%                                  where the R2 jumper lives; the small size is expected because the
%                                  pair is deliberately LONG-RUN and IMPACT neutral (LR d log K/d log
%                                  UC -0.812 -> -0.8255, the structural value). XM-B4 adds the
%                                  (1-delta_k) capital-gains weight; XM-B3a re-points cg_k to the new
%                                  rp_k index. XM-B3b (the relative-price LEVEL leg) is SWITCH-GATED
%                                  OFF (chi_rpk=0) and contributes nothing to this pin. bk_ok holds
%                                  in both forward regimes (n_exp==nsfwrd==3 and ==11); R2 at 39.3%
%                                  of the verified 1.2311 boundary.
% 2026-08-09 XM-B3b ADOPTION re-pin: R2 1.090849322 -> 1.090767552 (-7.50e-05 rel, the largest R2
%                                  displacement of the business-investment programme); R1
%                                  2.221157629 -> 2.221158884 (+5.65e-07 rel, inside tol, re-pinned
%                                  so the pair is measured at one model). Moved by flipping
%                                  chi_rpk 0 -> 1 (principal's ruling): the relative price of
%                                  business capital goods now enters uc_k as a LEVEL at the derived
%                                  loading uc_k_ss/100, which is the FR-BDF eq.65 / ECB-MC
%                                  DE_Y_ITD form and opens the AU exchange-rate -> imported-
%                                  capital-goods -> investment channel (1-omega_pib = 32.2% of AU
%                                  business capital goods are imported). The R2 jumper lives in the
%                                  ib_nm PAC block, and this adds a whole new persistent driver to
%                                  its target, so a displacement an order larger than XM-B1/B2's is
%                                  expected. bk_ok holds in both forward regimes (n_exp==nsfwrd==3
%                                  and ==11); R2 at 39.3% of the verified 1.2311 boundary. See also
%                                  the NM_REV_EXEMPT adjudication in check_bk_var.m, which this
%                                  adoption required.
% 2026-08-09 XM-P DEMAND-DEFLATOR re-pin: R2 1.090767552 -> 1.090745458 (-2.03e-05 rel); R1
%                                  2.221158884 -> 2.221305094 (+6.58e-05 rel). Moved by the four
%                                  demand-deflator short-run cost loadings (au_pac.mod parameter
%                                  block, "Other deflator OLS"): alpha_pib -0.0861 -> 0,
%                                  alpha_pih -0.0554 -> 0.6100, beta_pih_m -0.0194 -> 0.0237,
%                                  alpha_px -0.0333 -> 0.3062, b_ECM_pih 0.0080 -> 0.07. All five
%                                  replaced INSIGNIFICANT estimates (|t| = 0.24 to 1.71); three were
%                                  wrong-signed. The displacement is expected and its DIRECTION is
%                                  the point: R2 moved AWAY from the boundary, and both forward
%                                  regimes' nominal margins IMPROVED (R2 pi_au peak -0.0433 ->
%                                  -0.0432; R1 -0.1375 -> -0.1361, i.e. MCE headroom against the
%                                  0.15 wall 8.3% -> 9.3%). bk_ok holds in both (n_exp==nsfwrd==3
%                                  and ==11); R2 still at 39.3% of the verified 1.2311 boundary.
%                                  REGIME=0 passed outright.
% 2026-08-09 XM-Q re-pin: R2 1.090745458 -> 1.090782617 (+3.41e-05 rel); R1 2.221305094 ->
%                                  2.221430536 (+5.65e-05 rel). Moved by the principal-authorised
%                                  §1.-28 deferrals: the energy/food CPI LEVEL ECMs (ECB-MC eq.40/41,
%                                  43/44 -- four new endogenous levels and two new EC gaps) and the
%                                  pi_c own lag rho_pc = 0.6609 (t=+17.02). A new state entering the
%                                  CPI aggregate and a new AR root in the model's central consumer
%                                  price both bear directly on the nominal block, so a displacement of
%                                  this order is expected. bk_ok holds in both forward regimes
%                                  (n_exp==nsfwrd==3 and ==11); R2 still at 39.3% of the verified
%                                  1.2311 boundary. ⚠ THE FULL-MCE NOMINAL MARGIN IMPROVED SHARPLY:
%                                  R1 pi_au peak -0.1361 -> -0.1078 %/q, i.e. headroom against the
%                                  0.15 wall 9.3% -> 28.1%. The wall §1.-23 reopened is now the least
%                                  binding it has been in this programme, and CPI persistence is why.
% 2026-08-09 XM-R re-pin: R2 1.090782617 -> 1.090795502 (+1.18e-05); R1 2.221430536 ->
%                                  2.221362724 (-3.05e-05). Moved by re-fitting the demand-deflator
%                                  short-run coefficients on a REPAIRED data layer:
%                                  data/l2_data_layer.mat carried a TIME-SCRAMBLED piQ (corr 0.0203
%                                  with the ABS GDP IPD at every lead/lag from -6 to +6, right
%                                  distribution, no time ordering; 1.0000 after regeneration), and
%                                  every deflator estimator reads it. alpha_pih 0.6100 -> 0.2560 and
%                                  alpha_px 0.3062 -> 0.5930 now carry SIGNIFICANT estimates rather
%                                  than XM-P's imposed values; the persistences moved only in the
%                                  third decimal. bk_ok holds in both (3 and 11); R2 unchanged at
%                                  39.3% of the boundary; MCE nominal margin essentially unmoved
%                                  (-0.1078 -> -0.1081).
% 2026-08-10 XM-F financial-block re-pin: R2 1.090795502 -> 1.090934522 (+1.27e-04 rel, the
%                                  largest R2 displacement since the P1 income package); R1
%                                  2.221362724 -> 2.221333849 (-1.30e-05 rel). bk_ok holds in
%                                  BOTH (n_exp==nsfwrd = 3 and 11) — determinacy is untouched;
%                                  only the jumper root moved. Two adjudicated changes:
%                                  (1) beta1_tp 1.0 -> 0 (the term premium's domestic cyclical
%                                  loading, never estimated, wrong-signed against every AU point
%                                  estimate, and double-counting chi_i10y_pv), and (2) the
%                                  mortgage-rate VINTAGE correction omega_lh 0.8829 -> 1.0 /
%                                  rho_lh 0.7996 -> 0.7917 / spread_lh 0.6851 -> 0.6183, off the
%                                  posted-Standard rate onto the discounted vintage. Both touch
%                                  the long rate, so an R2 move of this size is expected: (1)
%                                  removes a cycle->i_10y_eh leg outright and (2) severs i_10y
%                                  from i_lh (omega_lh=1 leaves the mortgage rate pure-cash), so
%                                  the long rate loses one of its four domestic readers.
%                                  Behaviour: VAR monetary trough -0.5123 -> -0.5192 (1.3%
%                                  deeper), HYBRID -0.5248 -> -0.5267, MCE -0.4925 -> -0.5031;
%                                  the visible move is VAR s_gap peak +0.9444 -> +0.7448 (-21%,
%                                  the alpha_s_rlong leg reads i_10y_eh and beta1_tp was feeding
%                                  it) with pi_au essentially unmoved (-0.0545 -> -0.0548)
%                                  because the FX change is in the Q19 tail, not the Q5 peak.
%                                  ⚠ MCE nominal margin WORSENS: -0.1081 -> -0.1127 against the
%                                  0.15 wall, headroom 27.9% -> 24.9%. Disclosed, not blocking.
%   2026-08-10 (VAR-EXPECTATIONS re-read, register §1.-33): R2 1.090934522 -> 1.090951449
%                                  (drift +1.55e-05, i.e. +0.0014% of level; bk_ok=1 throughout,
%                                  determinacy never in question -- the jumper root moved because
%                                  the belief companion did). CAUSE: the two adopted belief
%                                  persistences, rho_u_gap 0.9123 -> 0.8261 and rho_g_belief
%                                  0.8823 -> 0.7399, both of which were PRIOR-DOMINATED
%                                  calibrations (4-9% data contraction) overriding significant
%                                  estimates; h_pac x6 and all five pv_* literals regenerated.
%                                  R1 (full-MCE) drift -1.74e-10 => UNCHANGED, correctly: the
%                                  b_* block is not built under REGIME=1.
%                                  ★ THE HEADLINE IS A SIGN FIX, NOT A MAGNITUDE: the VAR-regime
%                                  monetary FX response was a DEPRECIATION (s_gap peak +0.745%
%                                  @Q20) while both forward regimes appreciated (-0.336 @Q4,
%                                  -0.642 @Q4). It is now -0.523% @Q7, i.e. the three regimes
%                                  finally agree in sign. Mechanism: pv_i_uip loads b_u_gap at
%                                  -15.65 (the largest term in the vector), so an over-persistent
%                                  belief unemployment gap turned the expected policy path
%                                  NEGATIVE within ~6q of a tightening; cumulative 16q pv_i_uip
%                                  response to 100bp goes +0.027 -> +0.644. Magnitudes: VAR yhat
%                                  -0.5192 -> -0.5380, HYBRID -0.5267 -> -0.5281, MCE unmoved.
%   2026-08-10b (Tier-3 Leg D kappa_w re-pin, same register entry): R1 2.221333849 -> 2.221311893.
%                                  Re-pinned although the gate PASSED: the measured drift was
%                                  -9.88e-06 against a 1e-5 tolerance, i.e. 99% of budget consumed,
%                                  so the NEXT change of any size would have tripped R1 and been
%                                  mis-attributed. Cause is kappa_w 351.7 -> 416.9313 (the wage
%                                  Phillips slope enters the forward solution). R2 unmoved
%                                  (+3.19e-10) -- kappa_w does not touch the HYBRID jumper root.
%                                  ⚠ MCE nominal margin THINS: pi_au -0.1127 -> -0.1296 %/q against
%                                  the 0.15 wall, headroom 24.9% -> 13.6%. Disclosed, not blocking;
%                                  this is the narrowest the MCE nominal margin has been.
% 2026-08-11 kappa_w RE-PIN + belief-package settle: R2 1.090951449 -> 1.090946524 (-4.51e-06 rel,
%                                  45% of budget, PASSING); R1 2.221311893 -> 2.221311789 (-4.70e-08).
%                                  TWO DISTINCT CAUSES, separated because they attribute differently.
%                                  R2 is the RULING-1/3 BELIEF PACKAGE (beta_pc_m_belief 0.0193 et al.
%                                  + the h_pac/pv regen): the five pv_* literals ARE the forward jumpers
%                                  under REGIME=2, so re-minting them re-prices that root directly. It
%                                  had sat unadjudicated since the package landed. R1 is kappa_w
%                                  416.9313 -> 417.2426 (Tier-3 Leg D), the parameter the 2026-08-10
%                                  re-pin already identified as R1-touching and R2-neutral -- and the
%                                  split here CONFIRMS that attribution independently: kappa_w moved R1
%                                  and left R2 bit-identical (1.090946524 before and after the re-pin),
%                                  while the package moved R2 and left R1 alone. Both re-pinned so the
%                                  pair is measured at ONE model. Tolerance NOT widened. Determinacy
%                                  never in question (bk_ok=1 throughout, n_exp==nsfwrd in both).
EIG_PIN = struct('R2', 1.089515857, 'R1', 2.221311789);
% R2 RE-PINNED 2026-08-11e (C2, theta_nfa 0.05 -> 0.025 PAIRED with alpha_s_nfa 0.002 -> 0.000844):
% 1.089419134 -> 1.089515857, drift +8.88e-05 relative (8.9x the 1e-5 budget), and UPWARD this time.
% Determinacy holds throughout (n_exp == nsfwrd = 3); R1 unmoved, not re-pinned; tolerance NOT widened.
% ★ THIS DRIFT IS EXPLAINED BEFORE IT IS ACCEPTED, by an independently measured eigenvector rather
% than by inference: fx_root_probe.m read this root's composition and found nfa_gdp loading 0.32 on
% it. A change to the NFA block's own decay MUST therefore move it, and the sign is the expected one
% (a slower stock -- theta_eff 0.0433 -> 0.0183 -- lengthens the FX/traded-price root). The move is
% 9.7e-05 in ABSOLUTE terms on a root of 1.0895, and the determinacy margin is essentially unchanged
% (39.2% -> 38.7% consumed). research/theta_nfa_scoping_2026-08-11/.
% R2 RE-PINNED 2026-08-11d (W6, XM-T2/T3): 1.090589715 -> 1.089419134, drift -1.07e-03, the largest
% of the five and again DOWNWARD. Determinacy holds (n_exp == nsfwrd = 3); R1 unmoved (+3.33e-07),
% not re-pinned; tolerances NOT widened. ★ THIS ONE IS NO LONGER A MYSTERY. fx_root_probe.m
% (2026-08-11) read the EIGENVECTOR of this root: it loads on p_Qm_level (1.000), pv_i_uip (0.729),
% e_level / pcm_aud_level / p_oil_aud_level / p_fuel_aud_level (0.666 each) and the import/export
% deflator chain (0.38-0.56) -- i.e. it is the FX-LEVEL AND TRADED-PRICE root, with pv_i_uip as its
% forward leg. Note s_gap ranks only 71st (loading 0.013), so it is NOT 'the s_gap root'. XM-T2/T3
% re-points the trade targets at (pcm_aud_level - pQ_level_nm), which is exactly that chain, so a
% larger displacement here is EXPECTED rather than alarming. Sensitivity confirms it: a +1%
% perturbation moves |root| by -1.07e-02 for beta_uip against +3.5e-05 for alpha_s_uip, -1.5e-06 for
% lambda_ppp, +3.4e-10 for kappa_w and +1.1e-15 for rho_s. beta_uip OWNS this root by three orders of
% magnitude -- which is why the deferred beta_uip question is also the determinacy question.
% R2 RE-PINNED 2026-08-11c (W4c, lambda_ppp 0.0709 -> 0.0937 on the BIS panel): 1.090631304 ->
% 1.090589715, drift -3.81e-05 against a 1e-05 tolerance. Same signature as the 08-11b re-pin below
% and the same adjudication: determinacy holds (n_exp == nsfwrd = 3), and the root moved DOWN again,
% i.e. FURTHER from the boundary -- a faster FX-side anchor is stabilising, not destabilising, which
% is the direction theory predicts. R1 (full-MCE) unmoved at 2.221311789 (drift -1.61e-07), NOT
% re-pinned. Tolerance NOT widened. ⚠ This is the FOURTH consecutive re-pin caused by an FX-block
% change (R1/cp_gap, R-B, now W4c); the clustering noted below is now a pattern, and the R2 root is
% evidently the FX jumper's. Worth a scoped look before the next FX edit rather than after.
% R2 RE-PINNED 2026-08-11b (R-B, the FX-side PPP anchor -- register 1.-32's ruling owed, answered):
% 1.090896954 -> 1.090631304, drift -2.44e-04 against a 1e-05 tolerance, i.e. 24x budget. DETERMINACY
% HOLDS (bk_ok: n_exp == nsfwrd = 3) and the root moved DOWN -- FURTHER from the boundary, not nearer;
% the HYBRID determinacy margin reads 39.2% consumed, 14.05% of level left. Cause: PPPANCHOR adds a
% lagged error-correction on e_level, which feeds pcm_aud_level -> import prices -> the nominal block,
% and in HYBRID the financial jumpers are forward while the real side is VAR, so that loop re-prices
% the R2 root. ⚠ The MECHANISM is inferred; what is MEASURED is the displacement and that R1 is
% untouched. R1 (full-MCE) UNCHANGED at 2.221311789 -- measured drift +1.21e-08, inside tolerance, so
% NOT re-pinned (same convention as the 2026-08-11 entry). This is the third consecutive re-pin whose
% cause is an FX-block change; that clustering is itself worth watching. EIG_DRIFT_TOL NOT widened.
% [superseded] previous pin note: 1.090946524 -> 1.090896954, drift -4.54e-05 against a 1e-05
% tolerance. DETERMINACY HOLDS THROUGHOUT (bk_ok: n_exp == nsfwrd = 3); the jumper root MOVED, it
% did not cross. Cause: R1 removes cp_gap from the alpha_s_rlong leg, which changes the FX jumper's
% own feedback loop in the forward branch. R1 (full-MCE) is UNCHANGED at 2.221311789 -- measured
% drift +5.94e-07, inside tolerance, so it is NOT re-pinned. EIG_DRIFT_TOL was not widened.
EIG_DRIFT_TOL = 1e-5;                     % RELATIVE. See "deliberately tighter" above.
regnum_eig = 2; tok_eig = regexp(flags, 'REGIME=(\d+)', 'tokens', 'once');
if ~isempty(tok_eig), regnum_eig = str2double(tok_eig{1}); end
if regnum_eig == 1, eig_pin = EIG_PIN.R1; else, eig_pin = EIG_PIN.R2; end
eig_drift = NaN;
if solved && ~isnan(maxeig), eig_drift = (maxeig - eig_pin)/eig_pin; end
drift_ok = solved && ~isnan(eig_drift) && (abs(eig_drift) <= EIG_DRIFT_TOL);
irf_ok  = solved && (abs(yhat_peak) < 2.0) && (abs(sgap_peak) < 5.0);   % SANE magnitude (real/FX block)
% --- FX SIGN ASSERTION on the monetary shock (2026-08-10, register §1.-33) -------------------
% A 100bp tightening must APPRECIATE the AUD (s_gap < 0; the UIP equation enforces the sign via
% -alpha_s_uip*pv_i_uip with alpha_s_uip > 0). The forward regimes have always had this right --
% it was the PRODUCTION VAR regime that shipped a wrong-signed response (+0.745% @Q20) for several
% re-pin cycles because nothing tested the sign. The assertion is mirrored here so the property is
% guarded in all three regimes rather than only the one that broke; see check_bk_var.m for the
% full diagnosis. Kept OUT of irf_ok so the report can distinguish "insane magnitude" from
% "wrong sign" -- they have completely different causes.
%
% ⚠ RE-SPECIFIED 2026-08-11, mirroring check_bk_var.m -- read the long note there for the
% derivation. In summary: the response is TWO-PHASE in all three regimes (appreciation trough
% Q3/Q4/Q7, depreciation hump Q15-Q20), so max|s_gap| reports which phase is BIGGER, not the sign.
% The replacement is two legs, and the second carries the power -- verified against the historical
% wrong-signed configuration at 567617b9, which had a perfectly well-formed appreciation phase
% (first-12q mean -0.2954) and was distinguished only by its hump/trough ratio (1.420 vs 0.969).
% An appreciation-phase test alone would therefore have been a WEAKENING.
% Pins are per regime and were measured at one model on 2026-08-11 (diagnostics/fx_sign_phases.m).
% The forward regimes are not close to their flip point (0.137 and 0.612); REGIME=0 is, and its
% hump is majority-owned by the FEER leg whose rho_s level gain is register M7's open item.
FX_WIN       = 12;                                              % transmission horizon, quarters
FX_PHASE_PIN = struct('R2', 0.796661, 'R1', 0.214134);          % |hump|/|trough|
% RE-PINNED 2026-08-11 (R1 LANDED, principal sign-off): R2 0.612466 -> 0.796661, R1 0.137399 ->
% 0.214134. CAUSE, and it is the same in both: the alpha_s_rlong leg now reads i_10y_eh NET OF
% cp_gap, so the sovereign premium no longer damps the monetary depreciation hump. Under a
% tightening, output falls -> the fiscal position worsens -> cp_gap rises -> the OLD leg produced
% extra APPRECIATION, holding the hump down. That damping was WRONG-SIGNED (in UIP a fall in the
% country premium APPRECIATES), so removing it is correct economics and the larger hump is an
% UNMASKING, not a degradation -- the same pattern as the FEER leg before FIX-A, and uc_h_gap /
% b_s_gap before that. The APPRECIATION phase is essentially untouched in both regimes (R2 trough
% -0.3207%, R1 -0.6822%), i.e. the monetary-transmission claim fx_ok guards is unaffected.
% ⚠ FX_PHASE_TOL was NOT widened. ⚠ Both remain below 1.0, past which the medium-run FX response
% would reverse sign; R2 now sits 0.20 from that boundary. research/sgap_wedge_2026-08-11/.
                                                                % AFTER the kappa_w 417.2426 re-pin (was
                                                                % R2 0.612364 / R1 0.137220 at kappa_w
                                                                % 416.9313). Moves of +1.0e-04 and +1.8e-04
                                                                % -- kappa_w feeds the wage block, which
                                                                % reaches s_gap through the price legs.
                                                                % Re-pinned so all pins sit at ONE model.
FX_PHASE_TOL = 0.02;                                            % ABSOLUTE. Adjudicate and re-pin; never widen.
if regnum_eig == 1, fx_phase_pin = FX_PHASE_PIN.R1; else, fx_phase_pin = FX_PHASE_PIN.R2; end
fx_trough = NaN; fx_tq = NaN; fx_hump = NaN; fx_hq = NaN; fx_ratio = NaN;
fx_wmin = NaN; fx_wmean = NaN;
if solved && ~isempty(sgap_path)
    [fx_trough, fx_tq] = min(sgap_path);  [fx_hump, fx_hq] = max(sgap_path);
    fx_ratio = max(fx_hump, 0) / max(abs(fx_trough), eps);
    w = sgap_path(1:min(FX_WIN, numel(sgap_path)));
    fx_wmin = min(w); fx_wmean = mean(w);
end
fx_ok       = solved && (fx_wmin < 0) && (fx_wmean < 0) && (fx_tq <= FX_WIN);
fx_phase_ok = solved && (fx_ratio <= fx_phase_pin + FX_PHASE_TOL);
if solved && ~fx_phase_ok
    warning('check_bk:fxPhase', ['MONETARY FX PHASE BALANCE MOVED (REGIME=%d): |hump|/|trough| = %.6f ' ...
        '(hump %+.4f%% @Q%d vs trough %+.4f%% @Q%d) against pin %.6f (+%.2f). ADJUDICATE AND ' ...
        'RE-PIN -- do not widen the tolerance.'], regnum_eig, fx_ratio, fx_hump, fx_hq, fx_trough, ...
        fx_tq, fx_phase_pin, FX_PHASE_TOL);
end
% NOMINAL-block plausibility bounds (peer-grounded): the deepest peer CPI response is ~0.45 pp p.a.
% (RBA Beckers VAR) = ~0.11 %/q; a 100bp shock moving quarterly CPI > 0.15 %/q (~0.6 pp p.a.) or wage
% > 0.5 %/q is implausibly deep (see research/MONETARY_PRICE_IRF_COMPARISON). Passes all sensible
% regimes (baseline + D6-MCE CPI ~0.03, wage ~0.08); catches the D6 backward-regime over-amplification.
CPI_BOUND = 0.15; WAGE_BOUND = 0.50;   % %/quarter
nom_ok  = solved && (isnan(pi_au_peak) || abs(pi_au_peak) < CPI_BOUND) ...
                 && (isnan(pi_w_peak)  || abs(pi_w_peak)  < WAGE_BOUND);
% reversion: the old test compared |end| to the abs-max of the SAME vector (holds
% identically — a diverging IRF passed). Real tests: yhat must come back inside
% frev x its EARLY-window peak; nfa_gdp is I(1) so it must CONVERGE (flat tail,
% |last - last-8| small), not revert to zero (it legitimately shifts level).
rev_ok  = solved && (yp_early > 1e-9) && (abs(yhat_end) < frev * yp_early) ...
          && (isnan(nfa_tail_drift) || nfa_tail_drift < 0.05);
gate_ok = ok && bk_ok && drift_ok && irf_ok && nom_ok && rev_ok && ss_ok && fx_ok && fx_phase_ok;
gs = 'FAIL'; if gate_ok, gs='PASS'; end

% --- C5 (2026-07-11, AUDIT_FINDINGS.md Finding 5, item ii): per-regime report filenames.
% Previously this ALWAYS wrote the single file check_bk_report.txt regardless of which regime
% was actually run -- gate_all_regimes.sh ran R0/R2/R1 in sequence through this same file and
% then `git checkout --`'d it back to whatever was last committed, i.e. the full-MCE (R1) run's
% evidence was generated then immediately discarded, and the committed file's regime provenance
% depended entirely on which regime someone happened to run+commit last (the exact REGIME=1-vs-
% HYBRID mislabel the audit found). Now: ALWAYS write a regime-labeled file, and additionally
% mirror to the canonical check_bk_report.txt ONLY for the default regime (HYBRID/REGIME=2), so
% existing "check_bk_report.txt = HYBRID" references stay valid without ever risking a silent
% overwrite by a non-default run.
regnum = 2; tok = regexp(flags, 'REGIME=(\d+)', 'tokens', 'once'); if ~isempty(tok), regnum = str2double(tok{1}); end
regname = 'HYBRID'; if regnum == 1, regname = 'full-MCE'; elseif regnum ~= 2, regname = sprintf('REGIME=%d', regnum); end

L = {};
L{end+1} = sprintf('========== au_pac forward-regime gate (%s / REGIME=%d) ==========', regname, regnum);
L{end+1} = sprintf('config flags: %s', flags);
L{end+1} = sprintf('decision rule solved (finite ghx): %d', solved);
L{end+1} = sprintf('explosive eig (|.|>1): %d   forward-looking nsfwrd: %d   [BK needs equal]', n_exp, nfwd);
L{end+1} = sprintf('max|eig| = %.9f   [DRIFT TRIPWIRE: pin %.9f, tol %.0e rel, measured drift %+.2e => drift_ok=%d]', ...
                   maxeig, eig_pin, EIG_DRIFT_TOL, eig_drift, drift_ok);
L{end+1} = sprintf('  [determinacy is bk_ok (n_exp==nsfwrd) above, NOT this line. A drift_ok=0 means the');
L{end+1} = sprintf('   jumper root MOVED, not that the model is unstable -- adjudicate, then re-pin EIG_PIN.]');
% CUMULATIVE margin, printed because the per-change drift above is individually tiny and the
% comment at EIG_PIN records that "the cumulative figure is what should be compared against the
% margin, and nothing does that automatically". Now something does. DET_BOUNDARY is the measured
% determinacy limit (ROOT_DISPLACEMENT_RULING.md §4, REGIME=2 only) -- see the PROVENANCE CAVEAT
% above: it is one untracked number and has not been independently re-measured.
if regnum_eig == 2
    DET_BOUNDARY = 1.231121;   % verified-determinate point, gates/determinacy_boundary_report.txt (2026-08-07 W1/chi_xddx vintage; boundary is beyond this)
    L{end+1} = sprintf('DETERMINACY MARGIN: max|eig| %.6f of verified-determinate point %.4f => %.1f%% consumed, %.2f%% of level left', ...
                       maxeig, DET_BOUNDARY, 100*(maxeig-1)/(DET_BOUNDARY-1), 100*(DET_BOUNDARY-maxeig));
    L{end+1} = sprintf('  [cumulative, NOT this change. Advisory: bk_ok is the gate. Provenance: gates/determinacy_boundary_report.txt (tracked, one-ray).]');
end
L{end+1} = sprintf('max|static resid @ dr.ys| = %.3e  [< 1e-6; replaces the nocheck-disabled Dynare SS check]', maxres);
L{end+1} = sprintf('100bp eps_i IRF: yhat_au peak %+.4f%% (end %+.4f%%) ; s_gap peak %+.4f%% ; nfa_gdp peak %+.4f%% (end %+.4f%%, tail drift %.4f)', yhat_peak, yhat_end, sgap_peak, nfa_peak, nfa_end, nfa_tail_drift);
L{end+1} = sprintf('  [SANE: |yhat|<2%%, |s_gap|<5%% ; revert: |yhat end| < %.2f x Q1-%d peak ; nfa_gdp tail drift(8q) < 0.05]', frev, Wrev);
L{end+1} = sprintf('NOMINAL block: pi_au peak %+.4f%%/q [<%.2f] ; pi_w peak %+.4f%%/q [<%.2f]  => nom_ok=%d', pi_au_peak, CPI_BOUND, pi_w_peak, WAGE_BOUND, nom_ok);
if fx_ok, fxs = 'SIGN OK: AUD appreciates on a tightening'; else, fxs = 'SIGN WRONG: AUD DEPRECIATES on a tightening'; end
L{end+1} = sprintf('  [FX SIGN over Q1-%d: min %+.4f%% mean %+.4f%% trough %+.4f%% @Q%d => %s]  (s_gap<0 = appreciation; fx_ok=%d)', FX_WIN, fx_wmin, fx_wmean, fx_trough, fx_tq, fxs, fx_ok);
L{end+1} = sprintf('  [FX PHASE: hump %+.4f%% @Q%d / trough %+.4f%% @Q%d => ratio %.6f vs pin %.6f (+%.2f)  fx_phase_ok=%d]', fx_hump, fx_hq, fx_trough, fx_tq, fx_ratio, fx_phase_pin, FX_PHASE_TOL, fx_phase_ok);
L{end+1} = sprintf('%s GATE: ran=%d solved=%d ss=%d bk(nexp==nfwd)=%d drift=%d irf=%d nom=%d revert=%d fx=%d fxphase=%d  => %s', upper(regname), ok, solved, ss_ok, bk_ok, drift_ok, irf_ok, nom_ok, rev_ok, fx_ok, fx_phase_ok, gs);
L{end+1} = sprintf('===================================================');
txt = strjoin(L,'\n'); fprintf('\n%s\n', txt);
fid=fopen(sprintf('gates/check_bk_report_regime%d.txt', regnum),'w'); fprintf(fid,'%s\n',txt); fclose(fid);   % gates/ prefix (CWD=dynare/ convention): fixed 2026-08-03 -- the un-prefixed write stranded per-regime reports at dynare/ top level while stale 27-Jul copies sat in gates/ looking like evidence
if regnum == 2   % default/HYBRID: also mirror to the canonical filename (back-compat; unambiguous now that R1/R0 never touch it)
    fid=fopen('gates/check_bk_report.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);
end

assert(gate_ok, ['check_bk %s GATE FAILED: ran=%d solved=%d ss=%d bk=%d drift=%d irf=%d nom=%d revert=%d fx=%d ' ...
       '(n_exp=%d nsfwrd=%d max|eig|=%.9f pin=%.9f drift=%+.2e tol=%.0e maxres=%.2e yhat=%+.4f%% s_gap=%+.4f%% pi_au=%+.4f%%/q pi_w=%+.4f%%/q)' ...
       '\n  NB drift=0 with bk=1 means the jumper root MOVED but determinacy HOLDS -- see the re-pin' ...
       '\n  procedure at the EIG_PIN definition. Do NOT widen EIG_DRIFT_TOL to make a change fit.'], ...
       upper(regname), ok, solved, ss_ok, bk_ok, drift_ok, irf_ok, nom_ok, rev_ok, fx_ok, n_exp, nfwd, maxeig, eig_pin, eig_drift, EIG_DRIFT_TOL, maxres, yhat_peak, sgap_peak, pi_au_peak, pi_w_peak);
fprintf('check_bk %s GATE PASSED.\n', regname);

function v = local_getp(pn, pv, s, d)
    ix = find(strcmp(pn, s), 1);
    if isempty(ix), v = d; else, v = pv(ix); end
end
