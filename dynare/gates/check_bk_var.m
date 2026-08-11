% check_bk_var.m -- gate for the VAR-based (REGIME=0) AUSPAC, the ECB-BASE rebuild default.
%
% REGIME=0 is PURELY BACKWARD (maximum_lead=0): no forward jumpers, so Dynare's
% Blanchard-Kahn / decision-rule machinery (check_bk.m, edim==5) does NOT apply. The
% correct stability object is the linearised backward transition T = -J0\Jm1:
%   - max|eig(T)| <= 1 (unit roots for the I(1) levels; everything else stationary; no
%     eigenvalue > 1 => no explosive/diverging mode), AND
%   - the monetary IRF is SANE in MAGNITUDE (this is the load-bearing addition the design
%     workflow flagged: max|eig(T)|<=1 ALONE passes the broken pure-VAR -95% model, because
%     the I(1) accumulators sit at |eig|=1 and coexist with a catastrophic transient). So we
%     ALSO bound the 100bp eps_i IRF peaks and require mean-reversion.
%
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk_var"
% PASS = "check_bk_var GATE PASSED." exit 0.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n  = M_.endo_nbr; ne = M_.exo_nbr;

% --- steady state: oo_.dr.ys is the SS the solver actually used (oo_.steady_state is
% NEVER populated by stoch_simul — the old gate read it, got the driver's zeros vector,
% and the "max|steady_state| = 0" check could not fail; audit H3 2026-06-10). The real
% test is the STATIC RESIDUAL at dr.ys: the model equations must hold there. ---
ys = oo_.dr.ys;
% tol 1e-6: the H1 regen (2026-06-10) rewrote the pv_* literals in deviation form,
% so the old <=5.8e-4 raw-inflation-level leakage is gone; SS is an exact fixed point.
maxres = assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'check_bk_var', 'assert', false);
ss_ok = maxres < 1e-6;

% --- linearised dynamic Jacobian at the true SS (sparse 7.0 API; for an exactly linear
% model the Jacobian is point-independent, but evaluate at dr.ys for correctness) ---
yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1  = g1(:,        1 :   n);
J0   = g1(:,    n + 1 : 2*n);
Jp1  = g1(:,  2*n + 1 : 3*n);
Jexo = g1(:,  3*n + 1 : 3*n + ne);

backward = max(abs(Jp1(:))) < 1e-10;     % REGIME=0 must be purely backward
T = -(J0 \ Jm1);
R = -(J0 \ Jexo);
maxeig = max(abs(eig(T)));

% --- 100bp eps_i monetary IRF over 200q ---
H = 200; stdv = sqrt(diag(M_.Sigma_e));
ji = find(strcmp(M_.exo_names,'eps_i'),1);
sc = 0.25 / stdv(ji);
Y = zeros(n,H); Y(:,1) = R(:,ji)*stdv(ji)*sc; for t=2:H, Y(:,t)=T*Y(:,t-1); end
gv = @(v) Y(find(strcmp(M_.endo_names,v),1),:);
yhat = gv('yhat_au')*100; sgap = gv('s_gap')*100;
[yp,yq] = max(abs(yhat)); [sp,sq] = max(abs(sgap));
yhat_peak = yhat(yq); sgap_peak = sgap(sq);
yhat_end  = yhat(end);
% NOMINAL-block peaks (D6, 2026-06-22): pi_*/i_* are PERCENT-class (percent/quarter) -> NO x100.
% The yhat/s_gap bounds are blind to the price/wage block; bound peak quarterly CPI + wage too.
pi_au_v = gv('pi_au'); [~,pq]=max(abs(pi_au_v)); pi_au_peak = pi_au_v(pq);
pi_w_v  = gv('pi_w');  [~,wq]=max(abs(pi_w_v));  pi_w_peak  = pi_w_v(wq);

% --- G1 + S2.0: NON-MONETARY shock coverage at ECONOMIC normalisation (feature-flagged; OFF default) ---
% S2.0 (2026-06-08): shocks are scaled to POLICY-RELEVANT sizes (the gen_var_irf_charts.m convention:
% impulse = R(:,j)*target), so "in-band" means "the IRF to a STANDARD shock is economically sane" —
% NOT the earlier arbitrary 1-std detector. Targets: eps_g=1pp govt spending, eps_pcom=10% commodity,
% eps_q=1pp domestic demand, eps_q_us=1pp foreign demand, eps_wdr=1pp world demand. Bands are economic:
% a single standard shock should not move the output gap >2% or the AUD(RER) gap >6% (cf. 100bp monetary
% moves yhat_au ~1.4%). The blow-up at economic scale: 1pp govt -> yhat_au +72.9% (legacy). MAGNITUDE is
% the binding signal (gaps revert at max|eig(T)|=1.0); reversion kept as a secondary stationarity guard.
% Gap-target set ONLY (never the I(1) levels ln_x_level/ln_m_level/ln_wdr/nfa_gdp). Stage 1 ships OFF.
% T9 (2026-07-04 industry-PAC audit): non-monetary coverage now ON BY DEFAULT -- the monetary-only
% gate was exactly the blind spot the VAR-dl variant fell into (demand/fiscal/commodity blow-ups
% passed the gate). Set NONMON=0 to opt out (legacy bit-identical mode).
NONMON = str2double(getenv('NONMON')); if isnan(NONMON), NONMON = 1; end
nonmon_ok = true; nm_lines = {};                     % vacuously PASS when OFF -> bit-identical
if NONMON
    Hn = 400; frev = 0.10;
    yhat_band = 2.0; sgap_band = 6.0;                % ECONOMIC gap-target peak bands (S2.0)
    gap_targets = {'yhat_au','s_gap'};
    % {shock, label, economic target size}
    % col 3 = gap-target override (empty = default {yhat_au, s_gap}).
    % T9 2026-07-04: + PERMANENT ToT with FULL gap-target coverage. The FEER seam this line originally had to
    % exclude s_gap for (the -alpha_s_nfa*nfa_gdp leg held a permanent ~+0.68%/pp s_gap wedge) was believed
    % CLOSED the same day by the nfa_bar re-plumb: the FEER reads the NIIP net of its commodity-trend-implied
    % permanent level.
    % ⚠⚠ THAT CLOSURE CLAIM IS WITHDRAWN 2026-08-11 (M7 FIX-A). "s_gap reverts under eps_tot_perm too" was
    % TRUE OF THE MEASUREMENT BUT FALSE OF THE MECHANISM: s_gap reverted because the FEER leg, carrying the
    % REGIME=0-only 4.44x accumulation, was a strong enough stabiliser to SUPPRESS a wedge the other s_gap
    % legs produce. Weaken the leg and the wedge appears; remove it entirely and the wedge is LARGER still
    % (+0.0538% -> +0.0868% -> +0.1134% as alpha_s_nfa goes x4.44-gain -> FIX-A -> 0). The nfa_bar re-plumb
    % did fix what it claimed about the phi_fo slice; it did not close the seam. See NM_REV_EXEMPT_S below.
    nm_shocks = {'eps_g',0.01,{};  'eps_pcom',10.0,{};  'eps_q',0.01,{};  'eps_q_us',0.01,{};  'eps_wdr',0.01,{};  'eps_tot_perm',10.0,{}};   % doctrine-honest (2026-06-11): eps_g/eps_wdr fraction-class => 1pp = 0.01 (were 100x impulses)
    % ---- NM_REV_EXEMPT: the reversion leg is the WRONG TEST for the one PERMANENT shock ----
    % ADJUDICATED 2026-08-09 (XM-B3b adoption). eps_tot_perm is the ONLY unit-root shock in
    % nm_shocks; eps_g/eps_pcom/eps_q/eps_q_us/eps_wdr are all transitory and end at ~0.000.
    % "Does the GAP return to zero" is a stationarity requirement for a TRANSITORY shock. For a
    % PERMANENT real shock, in a model where potential is capital-inclusive (closed item,
    % family-universal) and the demand-vs-value-added reconciliation is deliberately un-forced
    % (theta_dem=0; register §1.-20, CLOSED), a permanent level wedge in the AGGREGATE gap is an
    % architectural property, not an instability. Four things make this a measurement, not an excuse:
    %   (i)   stationarity is verified INDEPENDENTLY and exactly -- max|eig(T)| = 1.000000, no root
    %         above unity, and diagnostics/xmB_totperm_probe.m traces yhat_au FLAT from Q400 to
    %         Q6000. It SETTLES. The reversion leg is a divergence detector; there is no divergence.
    %   (ii)  this file already says so, above: "MAGNITUDE is the binding signal (gaps revert at
    %         max|eig(T)|=1.0); reversion kept as a secondary stationarity guard."
    %   (iii) frev = 0.10 was calibrated against the MONETARY IRF, where "|end|/|peak| ~ 0.003,
    %         30x headroom". It was never calibrated for a permanent shock, and on the INCUMBENT
    %         model eps_tot_perm already sat at 9.1% -- one tenth of a point from firing. The
    %         threshold was mis-specified for THIS shock before XM-B3b existed.
    %   (iv)  this is NOT a switch-off. The MAGNITUDE leg stays binding, and the exempted ratio is
    %         PINNED and re-checked every run, so it cannot quietly grow. That is the EIG_PIN idiom
    %         (check_bk.m) applied to the permanent-shock tail: a mis-specified threshold replaced
    %         by a ratchet, not removed.
    % HOW TO RE-PIN: same procedure as EIG_PIN. Run; satisfy yourself the displacement is INTENDED
    % and that max|eig(T)| still holds at 1.0; paste the measured value with a one-line note.
    % Never widen NM_REV_PIN_TOL to make a change fit -- that is the failure mode this replaced.
    % PIN HISTORY (each value measured at the model stated, never inferred):
    %   0.0912 -- 2026-08-09, pre-XM-B3b incumbent (end -0.025% / peak -0.277%).
    %   0.1048 -- 2026-08-09, XM-B3b ADOPTED (chi_rpk=1): the relative-price LEVEL leg in uc_k gives
    %             a permanent ToT shock a permanent hold on the capital stock, hence on potential,
    %             which demand-side GDP does not fully follow (imported machines raise capacity
    %             without raising GDP). Principal's ruling, business-investment family re-read.
    %   0.1656 -- 2026-08-09, XM-Q ADOPTED (energy/food CPI level ECMs + pi_c own lag).
    %             ⚠⚠ THE RATIO FIRED ON AN IMPROVEMENT, AND THAT IS A FLAW IN THE METRIC, NOT IN
    %             THE MODEL. The NUMERATOR -- the permanent hold on output, which is the thing this
    %             ratchet exists to watch -- IS UNCHANGED at end = -0.029%. What moved is the
    %             DENOMINATOR: the transitory peak shrank -0.273% -> -0.173% (-37%) because XM-Q
    %             replaced the reduced-form commodity->CPI legs with the structural fuel-import
    %             channel, so a permanent ToT shock now produces more inflation, the Taylor rule
    %             leans harder, and the output dip is smaller. A ratio pin reads a smaller dip as a
    %             worse tail. max|eig(T)| = 1.000000 throughout; nothing about stationarity changed.
    %             THE LESSON, AND THE FIX: a ratchet on a RATIO can be tripped from either end. An
    %             ABSOLUTE pin on the tail itself (NM_END_PIN, added below) is added alongside, so
    %             the quantity that actually matters is ratcheted directly and the ratio can be
    %             re-pinned on its merits without ever un-watching the tail.
    NM_REV_EXEMPT  = {'eps_tot_perm','yhat_au'};   % {shock,gap-target} pair: reversion advisory, magnitude binding
    % ---- SECOND EXEMPT PAIR, ADDED 2026-08-11 WITH M7 FIX-A: (eps_tot_perm, s_gap) ----
    % ⚠⚠ READ THIS BEFORE CONCLUDING FIX-A DEGRADED ANYTHING. FIX-A did NOT create the permanent
    % s_gap wedge under a permanent ToT shock -- it UNMASKED one, and the masking is measured:
    %       FEER leg at the old REGIME=0 x4.44 gain : s_gap end +0.0538%
    %       FEER leg at FIX-A's gain (/4.44)        : s_gap end +0.0868%
    %       FEER leg switched OFF (alpha_s_nfa = 0) : s_gap end +0.1134%
    % Monotone in the leg's strength, and LARGEST with the leg gone. The wedge is therefore produced
    % by the OTHER s_gap legs and the over-strong FEER stabiliser was suppressing ~60% of it. That
    % also retires a claim: the T9 (2026-07-04) note above says the nfa_bar re-plumb CLOSED the FEER
    % seam so "s_gap reverts under eps_tot_perm too". It reverted because the stabiliser was strong
    % enough to hide the residual, not because the seam closed. The seam is OPEN and is now its own
    % register item -- the unmasked wedge belongs to alpha_s_pi / alpha_s_rlong / alpha_s_uip, each
    % of which still carries the branch's 1/(1-rho_s) = 4.44x on a permanent driver.
    % WHY EXEMPT-AND-PIN RATHER THAN WIDEN frev: identical reasoning to the yhat_au pair above --
    % this is the only PERMANENT shock in nm_shocks, a permanent level wedge in a gap is an
    % architectural property rather than an instability, and stationarity is verified INDEPENDENTLY
    % and exactly (max|eig(T)| = 1.000000, no root above unity). frev = 0.10 is NOT widened; the
    % mis-specified reversion test is replaced by a RATCHET on the quantity that actually matters.
    % Per the 2026-08-09 lesson recorded above -- a ratio ratchet can fire from either end, and here
    % the denominator legitimately HALVED (peak +1.207% -> +0.632%) -- the pin is on the ABSOLUTE
    % TAIL, not on the ratio.
    % ★★★ RETIRED 2026-08-11 WHEN R1 LANDED. The pair {'eps_tot_perm','s_gap'} now passes the
    % ORDINARY reversion test on its own merits (|end| = 0.0000%, rev = 1), so the exemption and its
    % absolute pin have nothing left to do. Set to a non-matching pair so `exempt_s` never fires and
    % the pair falls through to `ok = mag_ok && revert` like every other row. This is a TIGHTENING,
    % not a re-pin: an exemption is REMOVED and the standard frev = 0.10 test restored.
    % WHY IT CLOSED: R1 makes the alpha_s_rlong leg read i_10y_eh NET OF cp_gap. cp_gap was the ONLY
    % permanent component in that composite (measured: pv_i and tp both terminate at exactly 0), and
    % that leg was the whole wedge -- +0.1117% of it, 131%, against the FEER leg's offsetting
    % -0.0263%. With the driver gone every leg terminates at zero individually, so the closure is
    % STRUCTURAL rather than a cancellation. The 2026-08-11 attribution also RETIRED the hypothesis
    % recorded below (that the wedge was the branch's 4.44x on alpha_s_pi / alpha_s_uip): both of
    % those legs measured EXACTLY ZERO, and both FORWARD regimes -- which carry no rho_s at all --
    % left a wedge of the same order and the OPPOSITE sign. research/sgap_wedge_2026-08-11/.
    NM_REV_EXEMPT_S = {'',''};      % RETIRED (was {'eps_tot_perm','s_gap'}); see above
    NM_SGAP_END_PIN     = 0.0868;   % DEAD with the exemption above; kept only so the initialisation
                                    % and the historical record below stay readable.
    %   (historical) pinned |end| in %, eps_tot_perm -> s_gap, 10% impulse
    NM_SGAP_END_PIN_TOL = 0.010;    % ABSOLUTE, pp of the gap. Never widen this to fit a change;
                                    % re-pin deliberately, same procedure as NM_END_PIN.
    % ⚠ PROVENANCE OF 0.0868 -- WRONG HORIZON, INSIDE TOLERANCE (measured 2026-08-11, 1.-35 attribution).
    % 0.0868 is the Q200 value. THIS GATE reads s(end) with Hn = 400, where the path has drifted to
    % 0.0854. The pin was taken from diagnostics/m7_feer_ecform.m, which runs H = 200 -- and which also
    % builds its transition from oo_.dr.ghx rather than this gate's T = -(J0\Jm1). |0.0854-0.0868| =
    % 0.0014 vs tol 0.010, so the leg PASSES and nothing is broken; recorded so the next re-pin uses
    % the gate's own object at the gate's own horizon. diagnostics/m7_rlong_trace.m reproduces both
    % numbers side by side. research/sgap_wedge_2026-08-11/FINDINGS.md 2.1.
    %
    % ⚠⚠ AND THE ATTRIBUTION NOTE ABOVE IS NOW SUPERSEDED BY MEASUREMENT. "The wedge belongs to
    % alpha_s_pi / alpha_s_rlong / alpha_s_uip, each of which still carries the branch's 4.44x" is
    % WRONG on two counts. (i) alpha_s_pi and alpha_s_uip contribute EXACTLY ZERO at the terminal
    % (pv_i_uip and all 16 belief states terminate at 0 -- the companion is insulated and stationary,
    % so it cannot hold a permanent component); the wedge is alpha_s_rlong (+0.1117%, 131%) net of the
    % FEER leg (-0.0263%). (ii) the 4.44x AMPLIFIES but does not CAUSE: both FORWARD regimes, whose
    % branch carries no rho_s term at all, leave a wedge of the same order and the OPPOSITE sign
    % (HYBRID -0.0925%, full-MCE -0.0462%). Traced: the alpha_s_rlong composite terminal IS i_10y_eh,
    % and i_10y_eh = pv_i(0) + tp(0) + cp_gap(-0.012568) -- i.e. the SOVEREIGN PREMIUM, which a
    % permanent ToT boom compresses by 5.0bp annualised via the fiscal stocks. See FINDINGS.md 4 for
    % why that reaches s_gap with the wrong sign, and 5 for the expectations-hypothesis failure that
    % explains the cross-regime sign flip.
    %   0.1761 -- 2026-08-11, BOP-1 ADOPTED (chi_nfa_i net-interest leg in inc_out_gap).
    %             THE METRIC FIRED FROM ITS NUMERATOR THIS TIME, AND ONLY JUST: end -0.0286% ->
    %             -0.0290% (+1.4%), peak -0.1648% -> -0.1647% (flat). The 2026-08-09 lesson above
    %             worked exactly as designed -- NM_END_PIN, the absolute tail this ratchet exists to
    %             watch, is UNMOVED at 0.029 and PASSES (tol 0.006), so the ratio is re-pinned on its
    %             merits with the meaningful quantity still ratcheted. Interest now accrues on the
    %             permanent NIIP deterioration a permanent ToT shock leaves behind, which is a real
    %             (and correct) permanent hold; it is simply a tiny one.
    %   0.1376 -- 2026-08-11, M7 FIX-A LANDED. Fired from BOTH ends and DOWNWARD, which is the
    %             good direction: |end| -0.0290% -> -0.0249% (the permanent hold a permanent ToT
    %             shock keeps on output SHRANK) and |peak| -0.1647% -> -0.1807% (the transitory dip
    %             deepened). Cutting the FEER leg's REGIME=0-only 4.44x accumulation removes part of
    %             the permanent RER wedge a permanent ToT shock was leaving behind, so less of it
    %             survives to Q400. NM_END_PIN also improves and still PASSES (0.0249 vs pin 0.029,
    %             tol 0.006). Re-pinned; NM_END_PIN left at 0.029 deliberately -- it is a shrink-only
    %             tail watch and 0.0249 is inside it, so tightening it here would be gratuitous.
    %   0.1864 -- 2026-08-11, R1 LANDED. Fired from BOTH ends: |end| -0.0249% -> -0.0337% and
    %             |peak| -0.1807% -> -0.1807% (flat). Removing cp_gap from the FX leg removes an
    %             appreciation channel that was partly offsetting the permanent ToT effect on
    %             output, so slightly more of the shock survives to Q400. NM_END_PIN (the absolute
    %             tail, the quantity this ratchet exists to watch) is 0.0337 vs pin 0.029, tol
    %             0.006 => PASSES WITHOUT WIDENING, so it is deliberately LEFT AT 0.029: it is a
    %             shrink-only watch and raising it here would loosen the guard to fit a change.
    %   0.1988 -- 2026-08-11, XM-T2/T3 LANDED (W6). |end|/|peak| 0.1864 -> 0.1988 and |end|
    %             0.0337% -> 0.0417%. RE-PINNED DELIBERATELY, and this one is a REAL PROPERTY
    %             CHANGE, not a numerical drift -- read the adjudication before touching it.
    %             WHAT CHANGED: the trade targets now read a PERSISTENT relative price instead of
    %             the stationary RER gap. So a PERMANENT ToT improvement now produces a permanent
    %             real appreciation (s_bar), hence a permanent competitiveness loss, hence a small
    %             permanent hold on the output gap. That is Dutch disease with a permanent real
    %             channel -- which every comparator has and AUSPAC did not (register 1.-32).
    %             WHY IT IS ACCEPTED RATHER THAN TUNED AWAY: theta_rer_com = 0.214 was calibrated
    %             as 'the measured value at which a permanent ToT shock is REAL-NEUTRAL', so the
    %             obvious alternative is to re-tune it and restore neutrality. That is REFUSED,
    %             because on 2026-08-11 theta_rer_com was independently CORROBORATED on BIS
    %             effective rates -- -0.1980 (t -5.55) narrow and -0.1954 (t -6.41) broad, putting
    %             0.214 just 0.45 and 0.6 se away. Re-tuning it to hit a neutrality target would be
    %             imposing a STYLISED FACT against a SIGNIFICANT ESTIMATE, which is the one thing
    %             the 2026-06-14 lesson forbids. The estimate wins; exact real-neutrality of a
    %             permanent ToT shock is retired as a model property and recorded as such.
    %             SIZE: 0.0417%% of GDP held permanently from a 10%% PERMANENT ToT shock -- 4bp.
    %             Tolerances NOT widened (0.010 and 0.006 both unchanged).
    NM_REV_PIN     = 0.1988;                       % pinned |end|/|peak| for that pair
    NM_REV_PIN_TOL = 0.010;                        % ABSOLUTE ratio tolerance. Deliberately tight.
    % ---- NM_END_PIN: the tail itself, in levels, pinned independently of the ratio (2026-08-09) ----
    % Added because the XM-Q re-pin above showed the ratio moving purely through its denominator.
    % THIS is the economically meaningful quantity: the permanent hold a permanent ToT shock keeps
    % on the aggregate output gap, in per cent. It has been -0.025% / -0.029% / -0.029% across the
    % last three model vintages, i.e. it barely moves, which is exactly why pinning it is cheap and
    % informative. Never widen this to make a change fit; re-pin deliberately, same procedure.
    NM_END_PIN     = 0.0417;                       % pinned |end| in %, eps_tot_perm -> yhat_au (RE-PINNED 2026-08-11 W6, was 0.029 -- see the adjudication above; this is the permanent-Dutch-disease channel XM-T2/T3 opened, not drift)
    NM_END_PIN_TOL = 0.006;                        % ABSOLUTE, in percentage points of the gap
    nm_rev_pin_ok  = true; nm_rev_measured = NaN;
    nm_sgap_ok     = true; nm_sgap_end     = NaN;   % second exempt pair (eps_tot_perm, s_gap)

    for k = 1:size(nm_shocks,1)
        jk = find(strcmp(M_.exo_names, nm_shocks{k,1}),1); tgt = nm_shocks{k,2};
        if isempty(jk), nm_lines{end+1} = sprintf('  %-9s : (shock absent)', nm_shocks{k,1}); continue; end
        Yk = zeros(n,Hn); Yk(:,1) = R(:,jk)*tgt; for t=2:Hn, Yk(:,t)=T*Yk(:,t-1); end   % ECONOMIC impulse
        gts = gap_targets; if size(nm_shocks,2) >= 3 && ~isempty(nm_shocks{k,3}), gts = nm_shocks{k,3}; end
        for g = 1:numel(gts)
            row = find(strcmp(M_.endo_names, gts{g}),1);
            if isempty(row), continue; end
            band = sgap_band; if strcmp(gts{g},'yhat_au'), band = yhat_band; end
            s = Yk(row,:)*100; [pk,pq] = max(abs(s)); endv = s(end);
            mag_ok = pk < band;
            revert = (pk < 1e-9) || (abs(endv) < frev*pk);
            % NM_REV_EXEMPT (see the block above): for the one PERMANENT shock the reversion leg is
            % advisory, but the RATIO is pinned, so the tail is ratcheted rather than unwatched.
            exempt = strcmp(nm_shocks{k,1}, NM_REV_EXEMPT{1}) && strcmp(gts{g}, NM_REV_EXEMPT{2});
            exempt_s = strcmp(nm_shocks{k,1}, NM_REV_EXEMPT_S{1}) && strcmp(gts{g}, NM_REV_EXEMPT_S{2});
            tagx = '';
            if exempt_s
                % second exempt pair: magnitude binding, reversion advisory, ABSOLUTE tail pinned
                nm_sgap_end     = abs(endv);
                nm_sgap_pin_ok  = abs(nm_sgap_end - NM_SGAP_END_PIN) <= NM_SGAP_END_PIN_TOL;
                nm_sgap_ok      = nm_sgap_pin_ok;
                ok = mag_ok && nm_sgap_pin_ok;
                tagx = sprintf('  [PERMANENT shock: rev advisory; |end|=%.4f%% vs pin %.4f%% (tol %.3f) => end_ok=%d ; UNMASKED wedge, see NM_REV_EXEMPT_S]', ...
                               nm_sgap_end, NM_SGAP_END_PIN, NM_SGAP_END_PIN_TOL, nm_sgap_pin_ok);
            elseif exempt
                nm_rev_measured = abs(endv)/max(pk, eps);
                nm_rev_pin_ok   = abs(nm_rev_measured - NM_REV_PIN) <= NM_REV_PIN_TOL;
                nm_end_measured = abs(endv);
                nm_end_pin_ok   = abs(nm_end_measured - NM_END_PIN) <= NM_END_PIN_TOL;
                ok = mag_ok && nm_rev_pin_ok && nm_end_pin_ok;
                tagx = sprintf('  [PERMANENT shock: rev advisory; |end|/|peak|=%.4f vs pin %.4f (tol %.3f) => pin_ok=%d ; |end|=%.4f%% vs pin %.3f%% (tol %.3f) => end_ok=%d]', ...
                               nm_rev_measured, NM_REV_PIN, NM_REV_PIN_TOL, nm_rev_pin_ok, ...
                               nm_end_measured, NM_END_PIN, NM_END_PIN_TOL, nm_end_pin_ok);
            else
                ok = mag_ok && revert;
            end
            nonmon_ok = nonmon_ok && ok;
            nm_lines{end+1} = sprintf('  %-9s(x%4.1f) -> %-7s peak %+9.3f%% @Q%-3d end %+8.3f%%  mag<%.0f=%d rev=%d%s', ...
                nm_shocks{k,1}, tgt, gts{g}, s(pq), pq, endv, band, mag_ok, revert, tagx);
        end
    end
end

% --- gate predicates ---
back_ok = backward;
eig_ok  = maxeig <= 1 + 1e-6;                 % bounded transition (unit roots OK, none > 1)
irf_ok  = abs(yhat_peak) < 2.0 && abs(sgap_peak) < 5.0;   % SANE magnitude (catches the -9%/-95% blow-up)
% NOMINAL-block plausibility bounds (peer-grounded, see check_bk.m / MONETARY_PRICE_IRF_COMPARISON):
% deepest peer CPI ~0.45 pp p.a. = ~0.11 %/q; >0.15 %/q CPI or >0.5 %/q wage per 100bp is implausibly
% deep. Catches the D6 backward-regime nominal over-amplification the real/FX bounds are blind to.
CPI_BOUND = 0.15; WAGE_BOUND = 0.50;   % %/quarter
nom_ok  = abs(pi_au_peak) < CPI_BOUND && abs(pi_w_peak) < WAGE_BOUND;
% reversion: the old test compared |end| to the abs-max of the SAME vector, which holds
% identically (a diverging IRF passes). Real test: peak over an EARLY window, end must
% come back inside frev*peak (current model: |end|/|peak| ~ 0.003, 30x headroom).
Wrev = 40; frev = 0.10;
yp_early = max(abs(yhat(1:min(Wrev,numel(yhat)))));
rev_ok  = (yp_early > 1e-9) && (abs(yhat_end) < frev * yp_early);

% --- FX SIGN ASSERTION on the monetary shock (2026-08-10, register §1.-33) -------------------
% A 100bp tightening must APPRECIATE the AUD. Convention: s_gap < 0 = appreciation (it is the
% sign the UIP equation enforces -- s_gap = ... - alpha_s_uip*pv_i_uip + ... with alpha_s_uip > 0,
% so a higher expected domestic rate path lowers s_gap).
%
% WHY THIS EXISTS. The pin file already carried a [SIGN OK] assertion for the COMMODITY shock and
% none for the monetary one, and that gap let a wrong-signed production-regime response ship: the
% VAR-regime pin read s_gap peak +0.745% @Q20 (a DEPRECIATION) across several re-pin cycles while
% both forward regimes appreciated. Cause was an over-persistent belief unemployment gap driving
% pv_i_uip negative (it loads b_u_gap at ~-10, its largest term), so the expected policy path
% turned negative within ~6q of a tightening. Every other leg of this gate passed throughout --
% magnitude was sane, the IRF reverted, the nominal block was in band. Only the SIGN was wrong,
% and nothing tested it.
%
% ⚠ RE-SPECIFIED 2026-08-11. The peak test above was measuring something other than what it says.
% The response is TWO-PHASE in ALL THREE regimes -- an appreciation trough (VAR Q7, HYBRID Q3,
% MCE Q4) followed by a depreciation hump (Q15-Q20) -- so max|s_gap| over 200q reports WHICH PHASE
% IS BIGGER, not the sign of the monetary FX response. Measured hump/trough ratios at the
% 2026-08-11 configuration: MCE 0.137, HYBRID 0.612, VAR 0.969. The production regime sits 3% from
% the flip, which is why kappa_pi_belief appeared to have a hard ceiling between 7.0 and 8.0 --
% nothing structural breaks there, the two nearly-equal phases just swap ranking.
% (diagnostics/fx_sign_phases.m, fx_sign_decomp.m, fx_sign_sensitivity.m.)
%
% WHERE THE HUMP COMES FROM. Decomposed at the shipped configuration, the Q20 hump (+0.5443) is
% +0.3035 the -alpha_s_nfa*(nfa_gdp-nfa_bar) FEER leg, +0.1288 the PPP leg, +0.0744 the real-long
% leg and only +0.0375 the pv_i_uip belief leg. It is a NET-FOREIGN-ASSET STOCK ADJUSTMENT --
% tightening appreciates, the trade balance worsens, NIIP falls, the FEER leg pushes back -- which
% is a legitimate live channel, not a belief-block artefact. It is REGIME=0-sized because rho_s
% turns that leg's flow coefficient into a 1/(1-rho_s)=4.44x level gain here (0.889 pp RER per pp
% NIIP) that the forward branch does not have (0.200): register M7 / §5.21 / §5.36, still open.
% Measured in memory (diagnostics/fx_sign_sensitivity.m, nothing landed): at the forward branch's
% gain the VAR ratio falls 0.969 -> 0.443 and the appreciation DEEPENS to -0.6286.
%
% ⚠⚠ THE REPLACEMENT IS TWO LEGS, AND THE SECOND ONE CARRIES THE POWER. Verified against the
% historical defect at 567617b9 (the wrong-signed +0.745% @Q20 pin): that configuration had a
% PERFECTLY WELL-FORMED appreciation phase -- first-12q min -0.5245, mean -0.2954 -- so an
% appreciation-phase test ALONE would NOT have caught it and would have been a WEAKENING. What
% distinguished it was the ratio: 1.420 then versus 0.969 now. The old peak test was accidentally
% doing the ratio test's job. So: fx_ok states the economic claim and is now actually tested on the
% horizon over which it is a claim about monetary transmission; fx_phase_ok is a PINNED RATCHET on
% the phase balance, which is where the discriminating power lives. Both must hold.
FX_WIN       = 12;               % quarters. Transmission horizon: every regime's trough is inside
                                 % it (Q3/Q4/Q7, and Q7 historically) and every hump is outside it.
FX_PHASE_PIN = 0.929477;         % |hump|/|trough|, REGIME=0.
% ★★★ RE-PINNED UP 2026-08-11 WHEN R1 LANDED (principal sign-off): 0.449341 -> 0.929477. This
% REVERSES most of the move FIX-A bought earlier the same day, and that is understood and accepted,
% not overlooked. The hump grew +0.2825% -> +0.5743% @Q20 while the APPRECIATION phase -- the actual
% monetary-transmission claim, which fx_ok guards -- is essentially untouched (-0.6286% -> -0.6178%
% @Q7). CAUSE: the alpha_s_rlong leg now reads i_10y_eh NET OF cp_gap, so the sovereign premium no
% longer damps the hump. Under a tightening, output falls -> fiscal position worsens -> cp_gap rises
% -> the OLD leg produced extra APPRECIATION. That damping was WRONG-SIGNED: in UIP with a country
% premium, a FALL in the premium lowers the domestic rate AND APPRECIATES the currency, so the model
% had a commodity boom improving the fiscal position and WEAKENING the AUD. Removing it is correct
% economics and every reference model agrees (FR-BDF and ECB-(RE)BASE read policy-rate expectations
% only; ECB-BASE keeps the TERM premium, which R1 also keeps, and has no sovereign premium in its FX
% equation at all). The bigger hump is therefore an UNMASKING, not a degradation.
% ⚠ WHAT WAS BOUGHT WITH IT: the permanent-ToT s_gap wedge is CLOSED STRUCTURALLY (+0.0868% ->
% -0.0000%, every leg terminating at zero individually), which RETIRED the NM_REV_EXEMPT_S exemption
% entirely -- see that block above. An exemption was removed, not added.
% ⚠ FX_PHASE_TOL NOT WIDENED. ⚠ 0.9295 is 7% below 1.0, past which the medium-run FX response would
% reverse sign. That margin is thin and is the reason this is the THIRD re-pin of this quantity in
% three weeks; treat any further growth as blocking. Alternatives were measured and all failed:
% quasi-differencing the drivers (V1, transmission collapses 3.5x), dropping either rate leg
% (V2a/V2b), recalibrating (a_rl, a_uip) jointly, and structural strip-back -- every configuration
% keeping a live commodity channel lands above the forward range, because the R0-vs-forward gap IS
% the rho_s accumulation and shared coefficients cannot close a branch-asymmetric gap.
% research/sgap_wedge_2026-08-11/ (FINDINGS.md, FX_REFERENCE_COMPARISON.md, 21 artefacts).
%                                 % (historical) RE-PINNED DOWN 2026-08-11 when M7 FIX-A
                                 % landed: 0.999298 -> 0.449341. This is a RATCHET TIGHTENING, the
                                 % first this pin has had -- every prior move was upward. The hump
                                 % fell +0.5605% -> +0.2825% @Q19 while the appreciation DEEPENED
                                 % -0.5609% -> -0.6286% @Q7, so the improvement is in the tail only
                                 % and monetary transmission got better, not worse. REGIME=0 now sits
                                 % INSIDE the forward-regime range (full-MCE 0.1423 < 0.4493 <
                                 % HYBRID 0.6232) instead of above both. The headroom warning that
                                 % stood here for one morning is DISCHARGED. Provenance and the
                                 % rejected general correction: research/bop_netlending_2026-08-11/
                                 % M7_DEEP_DIVE.md and the FIX-A note at [name='s_gap'].
                                 % PRIOR HISTORY (the 2026-08-11 BOP-1 entry, kept because it records
                                 % why the pin was briefly at ~1.000): the chi_nfa_i net-interest leg
                                 % moved it 0.969508 -> 0.999298; that move was real, correct
                                 % economics, and is now more than reversed by FIX-A.
                                 % ⚠⚠ ADJUDICATED, NOT ABSORBED, AND THE HEADROOM IS NOW GONE. The
                                 % hump grew +0.5446% -> +0.5605% @Q20 (+2.9%) while the APPRECIATION
                                 % phase -- the actual monetary-transmission claim -- is untouched
                                 % (trough -0.5617% -> -0.5609% @Q7). Cause is understood and is the
                                 % correct economics: a tightening appreciates the AUD, worsens the
                                 % trade balance, accumulates foreign debt, and that debt now ACCRUES
                                 % INTEREST, so the later FEER correction is bigger. chi_nfa_i=0.50 is
                                 % estimated (HAC t 7.43, ex-COVID 0.483) and is not negotiable against
                                 % a stylised fact. HYBRID and full-MCE both still PASS fxphase.
                                 % ⚠⚠ BUT THE RATIO IS NOW 0.9993 ~ 1.000: at 1.0 the medium-horizon
                                 % DEPRECIATION exactly equals the impact APPRECIATION, and past it the
                                 % overshoot reverses the sign of the medium-run FX response. Only
                                 % FX_PHASE_TOL now stands between the model and that boundary. This is
                                 % the M7 quantity, and BOP-1 measured WHY it is so sensitive: the gain
                                 % is 1/theta_nfa = 20, and theta_nfa has NO empirical support at all
                                 % (AU NIIP/GDP AR(1) rho = 1.0078, ADF-style t = +0.52 -- a unit root
                                 % is not rejected). Treat any further growth in this hump as BLOCKING
                                 % and resolve M7 rather than re-pinning a third time.
                                 % research/bop_netlending_2026-08-11/.
FX_PHASE_TOL = 0.02;             % ABSOLUTE on the ratio. Deliberately tighter than the kappa_pi
                                 % move (~0.03 across 5.1182->8.5191): a change that shifts the
                                 % phase balance enough to matter must be ADJUDICATED and RE-PINNED,
                                 % never absorbed. Do not widen it. History:
                                 %   567617b9 (wrong-signed pin, pre-fix)  1.420
                                 %   efae26ff+bb00f5ed (sign fix)          0.969392
                                 %   4d184af1 + kappa_w 417.2426           0.969508  <- pinned
sgap_w  = sgap(1:min(FX_WIN, numel(sgap)));
[fx_trough, fx_tq] = min(sgap);  [fx_hump, fx_hq] = max(sgap);
fx_ratio = max(fx_hump, 0) / max(abs(fx_trough), eps);
fx_ok = (min(sgap_w) < 0) && (mean(sgap_w) < 0) && (fx_tq <= FX_WIN);
fx_phase_ok = (fx_ratio <= FX_PHASE_PIN + FX_PHASE_TOL);
if ~fx_ok
    warning('check_bk_var:fxSign', ['MONETARY FX SIGN WRONG: over the first %dq a 100bp tightening ' ...
        'gives s_gap min %+.4f%%, mean %+.4f%%, trough @Q%d. Expected a clear appreciation phase ' ...
        '(s_gap < 0) inside the transmission horizon. Check pv_i_uip -- if a belief state''s ' ...
        'loading has grown large enough to flip the sign of the expected policy path, that is the ' ...
        'cause. See register §1.-33.'], FX_WIN, min(sgap_w), mean(sgap_w), fx_tq);
end
if ~fx_phase_ok
    warning('check_bk_var:fxPhase', ['MONETARY FX PHASE BALANCE MOVED: |hump|/|trough| = %.6f ' ...
        '(hump %+.4f%% @Q%d vs trough %+.4f%% @Q%d) against pin %.6f (+%.2f). ADJUDICATE AND ' ...
        'RE-PIN -- do not widen the tolerance. Above 1.0 the published monetary FX peak becomes a ' ...
        'DEPRECIATION even though the appreciation phase is intact. The FEER leg owns most of the ' ...
        'hump; see register M7 before attributing this to whatever you just changed.'], ...
        fx_ratio, fx_hump, fx_hq, fx_trough, fx_tq, FX_PHASE_PIN, FX_PHASE_TOL);
end

gate_ok = back_ok && ss_ok && eig_ok && irf_ok && nom_ok && rev_ok && fx_ok && fx_phase_ok && (~NONMON || nonmon_ok);
gs = 'FAIL'; if gate_ok, gs='PASS'; end

lines = {};
lines{end+1} = sprintf('========== au_pac REGIME=0 (VAR) gate ==========');
lines{end+1} = sprintf('backward (max|Jp1|<1e-10): %d', back_ok);
lines{end+1} = sprintf('max|eig(T)| = %.6f   [<= 1+1e-6: bounded, unit roots OK]', maxeig);
lines{end+1} = sprintf('max|static resid @ dr.ys| = %.3e  [< 1e-6]   max|ys| = %.3f', maxres, max(abs(ys)));
lines{end+1} = sprintf('100bp eps_i IRF: yhat_au peak %+.4f%% @Q%d (end %+.4f%%) ; s_gap peak %+.4f%% @Q%d', yhat_peak, yq, yhat_end, sgap_peak, sq);
lines{end+1} = sprintf('  [SANE band: |yhat_au|<2.0%%, |s_gap|<5.0%% ; revert: |end| < %.2f x early-window(Q1-%d) peak]', frev, Wrev);
if fx_ok, fxs = 'SIGN OK: AUD appreciates on a tightening'; else, fxs = 'SIGN WRONG: no appreciation phase in the transmission horizon'; end
lines{end+1} = sprintf('  [FX SIGN over Q1-%d: min %+.4f%% mean %+.4f%% trough %+.4f%% @Q%d => %s]  (s_gap<0 = appreciation; fx_ok=%d)', ...
    FX_WIN, min(sgap_w), mean(sgap_w), fx_trough, fx_tq, fxs, fx_ok);
lines{end+1} = sprintf('  [FX PHASE: hump %+.4f%% @Q%d / trough %+.4f%% @Q%d => ratio %.6f vs pin %.6f (+%.2f)  fx_phase_ok=%d]', ...
    fx_hump, fx_hq, fx_trough, fx_tq, fx_ratio, FX_PHASE_PIN, FX_PHASE_TOL, fx_phase_ok);
lines{end+1} = sprintf('NOMINAL block: pi_au peak %+.4f%%/q [<%.2f] ; pi_w peak %+.4f%%/q [<%.2f]  => nom_ok=%d', pi_au_peak, CPI_BOUND, pi_w_peak, WAGE_BOUND, nom_ok);
if NONMON
    lines{end+1} = sprintf('--- NON-MONETARY shock coverage (NONMON=1; gap-targets revert to <%.0f%%*peak by Q400) ---', 10);
    for ii=1:numel(nm_lines), lines{end+1} = nm_lines{ii}; end
    lines{end+1} = sprintf('  nonmon_ok (all gap-targets revert): %d', nonmon_ok);
end
lines{end+1} = sprintf('VAR GATE: backward=%d ss=%d eig=%d irf=%d nom=%d revert=%d fx=%d fxphase=%d nonmon=%d(flag=%d)  => %s', back_ok, ss_ok, eig_ok, irf_ok, nom_ok, rev_ok, fx_ok, fx_phase_ok, nonmon_ok, NONMON, gs);
lines{end+1} = sprintf('================================================');
txt = strjoin(lines,'\n');
fprintf('\n%s\n', txt);
fid=fopen('gates/check_bk_var_report.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);

assert(gate_ok, ['check_bk_var GATE FAILED: backward=%d ss=%d eig=%d irf=%d nom=%d revert=%d fx=%d fxphase=%d nonmon=%d(flag=%d) ' ...
    '(max|eig(T)|=%.6f, yhat_au peak=%+.4f%%, s_gap peak=%+.4f%%, FX ratio=%.6f vs pin %.6f, pi_au=%+.4f%%/q, pi_w=%+.4f%%/q)' ...
    '\n  NB fx=0 means there is NO APPRECIATION PHASE in the first %dq -- the monetary FX sign is wrong, not that the model is unstable.' ...
    '\n     fxphase=0 is different and weaker: the appreciation phase is intact but the late DEPRECIATION hump has grown past the pin.' ...
    '\n     Adjudicate and re-pin FX_PHASE_PIN; do NOT widen FX_PHASE_TOL. Most of that hump is the FEER leg (register M7).'], ...
    back_ok, ss_ok, eig_ok, irf_ok, nom_ok, rev_ok, fx_ok, fx_phase_ok, nonmon_ok, NONMON, maxeig, yhat_peak, sgap_peak, fx_ratio, FX_PHASE_PIN, pi_au_peak, pi_w_peak, FX_WIN);
fprintf('check_bk_var GATE PASSED.\n');
