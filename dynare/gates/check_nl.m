% check_nl.m -- NONLINEAR-PATH GATE for the REGIME=0 production AUSPAC (P-B of the nonlinear-solve
% promotion). Asserts that the exact nonlinear backward solve (the FR-BDF-style reporting path,
% wp736 p.117) AGREES with the order-1 decision rule to FIRST order, diverging ONLY by genuine
% 2nd-order terms; that every period's Newton solve CONVERGES; that the model's nonlinearity count
% is the EXPECTED named set; and (2026-08-03, DESIGN_SPEC_v2 W1) that the Divisia reweighting
% PAYLOAD inside piQ is measured directly, never inferred from the Jacobian argument alone.
%
% gap(nl - lin) = Divisia payload (isolated by direct computation, W1.M10) + CES curvature
% (ln_QN_nm) + u_meas_bev leaf nonlinearity. The Jacobian census below can only prove WHICH rows
% are nonlinear, never how much of a shock's gap each row contributes -- that is what M10 does.
%
% CENSUS HISTORY: 1 (piQ only) -> 2 (piQ + ln_QN_nm, CES rewrite P-C) -> 3 (2026-08-03:
% + u_meas_bev). u_meas_bev (au_pac.mod:3053, BEVERIDGE=2 leaf: nairu_rep*exp(100*u_gap/nairu_rep))
% was ALWAYS nonlinear but invisible to the OLD scoped pn/pd probe (removed below) -- it never
% touched u_gap/nairu_rep -- while the gate's own per-shock report already showed u_meas_bev as
% the argmax gap variable for eps_i/eps_g, which is what surfaced the miss. Two independent
% mechanical scans (REVIEW_algebra-units.md Sec.6 over all 411 compiled RHS strings;
% REVIEW_closure.md Sec.1.3 by three scan methods) confirm the census is EXACTLY
% {piQ, ln_QN_nm, u_meas_bev} -- no endo x exo products exist anywhere in the model.
%
% *** CODED AGAINST POST-FIX EQUATION TEXT -- READ BEFORE RUNNING ON THE PRE-FIX TREE ***
% This gate's P4 probe, the piQ payload decomposition (M10), and the (A)/(B)/(C) legs assume the
% THREE main-session-only au_pac.mod edits E1/E2/E3 (DESIGN_SPEC_v2, "Main-session .mod edits")
% are ALREADY APPLIED: E1 recentres piQ's correction to (Delta p_i - Delta p~Q) and folds
% share_Qag_nom into the nm leg; E2 fixes share_Qnm_nom to actual (not potential) market VA;
% E3/E4 are comment-only and do not affect this gate. On the PRE-fix tree, TWO blocks are
% EXPECTED TO FAIL: P4 (the ag positive control), with the explicit message "ag fold-in absent:
% apply main-session edit E1 (DESIGN_SPEC_v2)", and the M10 transcription identity (trans_ok),
% because payload_decomp transcribes E1's recentred formula while the pre-fix piQ is
% non-recentred. Both are correct, diagnostic behaviour, not gate bugs. Do not "fix" either to
% pass pre-E1; the fix is to apply E1/E2, not to weaken the probes.
%
% CONCURRENCY WARNING: this gate owns dynare/au_pac/ and +au_pac/ (the shared Dynare build dir).
% NEVER run it concurrently with any other gate/pin/diagnostic script -- concurrent runs produce
% bogus results silently (established project hazard).
%
% "A gate report is not proof the gate ran" (2026-07-27 lesson): the header below stamps a
% timestamp plus compiled dims and the LIVE values of w_qn_nm/pi_ss_au read from M_.params at
% run time, so a stale committed report cannot be mistaken for a fresh PASS.
%
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_nl"
% PASS = "check_nl GATE PASSED." exit 0.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

% ---- W1.M2: named census set (replaces the bare count; order-free set comparison below) ----
NLSET = {'piQ','ln_QN_nm','u_meas_bev'};   % the complete census (2026-08-03; two independent mechanical scans)
EXPECT_NLROWS = numel(NLSET);
e = getenv('NL_ROWS'); if ~isempty(e), EXPECT_NLROWS = str2double(e); end   % override retained for emergency use; NOT an allowlist

ok = true;
try
    dynare au_pac.mod -DREGIME=0 nograph
catch ME
    ok = false; fprintf('[check_nl] dynare threw: %s\n', ME.message);
end

n  = M_.endo_nbr; ne = M_.exo_nbr; np = M_.param_nbr;
ys = oo_.dr.ys; params = M_.params;
rv = M_.dynamic_g1_sparse_rowval; cv = M_.dynamic_g1_sparse_colval; cp = M_.dynamic_g1_sparse_colptr;
vidx = @(v) find(strcmp(M_.endo_names,v),1);
sidx = @(s) find(strcmp(M_.exo_names,s),1);
pidx = @(p) find(strcmp(M_.param_names,p),1);

ss_maxres = NaN; ss_ok = ok;
if ok
    ss_maxres = assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'check_nl', 'assert', false);   % C5: folded into gate_ok below
    ss_ok = ss_maxres < 1e-6;
end

% --- order-1 transition + the PURELY-BACKWARD assertion (max_lead=0) ---
g1ss = full(au_pac.dynamic_g1([ys;ys;ys], zeros(1,ne), params, ys, rv,cv,cp));
Jm1 = g1ss(:,1:n); J0ss = g1ss(:,n+1:2*n); Jp1 = g1ss(:,2*n+1:3*n); Jexo = g1ss(:,3*n+1:3*n+ne);
backward_ok = ok && (max(abs(Jp1(:))) < 1e-10);
T = -(J0ss\Jm1); R = -(J0ss\Jexo);

% --- W1.M7: conditioning row -- the multiplier on Newton-tolerance error injection ---
rc = rcond(J0ss); if rc == 0, rcond_inv = Inf; else, rcond_inv = 1/rc; end

% --- live weights/params for the payload decomposition (M10) -- NEVER hardcoded ---
idxs = struct('pQ',vidx('pQ_level'), 'pQnm',vidx('pQ_level_nm'), 'pQm',vidx('p_Qm_level'), ...
              'pQg',vidx('p_Qg_level'), 'pQdw',vidx('p_Qdw_level'), 'snm',vidx('share_Qnm_nom'), ...
              'sag',vidx('share_Qag_nom'), 'sm',vidx('share_Qm_nom'), 'snmk',vidx('share_Qnmk_nom'), ...
              'sdw',vidx('share_Qdw_nom'), 'svasum',vidx('share_VA_sum_nom'), 'piQ',vidx('piQ'));
wts  = struct('qn_nm',params(pidx('w_qn_nm')), 'qn_ag',params(pidx('w_qn_ag')), 'qn_m',params(pidx('w_qn_m')), ...
              'pq_nm',params(pidx('w_pq_nm')), 'pq_m',params(pidx('w_pq_m')), 'pi_ss',params(pidx('pi_ss_au')));
i_cyc = vidx('pQ_level_nm_cyc'); i_nmlvl = vidx('pQ_level_nm');   % M8 unit-root drift pair

% ============================================================================================
% W1.M3 -- probe replacement. The OLD scoped pn/pd probe needed ASYMMETRIC ln_K_nm/ln_N_eff
% deltas because the CES depends on the DIFFERENCE K-N; a uniform delta left the CES row
% undetected. The random full-vector probe below moves K-N generically -- do not replace it
% with a hand-picked list again.
% ============================================================================================

% ---- P1 (full-vector, the real audit): 2 independent draws x 2 scales, finiteness-guarded ----
rng(20260803);
scales0 = [0.1, 0.01];
P1_results = {}; P1_ok = true;
for si = 1:numel(scales0)
    for draw = 1:2
        scale = scales0(si); g1p = [];
        for attempt = 1:5
            ypv = [ys;ys;ys] + scale*randn(3*n,1);   % each of the 3 time blocks perturbed independently
            g1p_try = full(au_pac.dynamic_g1(ypv, zeros(1,ne), params, ys, rv,cv,cp));
            if all(isfinite(g1p_try(:))), g1p = g1p_try; break; end
            scale = scale/2;   % closure-N5 guard: exp() rows (CES, u_meas_bev) can overflow
        end
        if isempty(g1p)
            P1_ok = false;
            P1_results{end+1} = struct('scale0',scales0(si),'draw',draw,'scale_used',scale, ...
                                        'names',{{'NONFINITE-AFTER-5-RETRIES'}},'ok',false); %#ok<AGROW>
            continue;
        end
        nlrows_p1 = find(any(abs(g1p-g1ss) > 1e-9, 2))';
        names_p1  = arrayfun(@(r) eqname(M_,r), nlrows_p1, 'uni',0);
        lead_ok   = max(abs(g1p(:,2*n+1:3*n)),[],'all') < 1e-10;   % numerics-N5: lead-check AT the perturbed point
        set_ok    = isequal(sort(names_p1), sort(NLSET));
        this_ok   = lead_ok && set_ok;
        if ~this_ok, P1_ok = false; end
        P1_results{end+1} = struct('scale0',scales0(si),'draw',draw,'scale_used',scale, ...
                                    'names',{names_p1},'ok',this_ok,'lead_ok',lead_ok); %#ok<AGROW>
    end
end

% ---- P2 (endo x exo): one draw perturbing y (scale 0.1) AND x = 0.1*randn(1,ne) ----
P2_ok = true; scale2 = 0.1; g1p2 = [];
for attempt = 1:5
    yp2v = [ys;ys;ys] + scale2*randn(3*n,1);
    x2   = scale2*randn(1,ne);
    g1p2_try = full(au_pac.dynamic_g1(yp2v, x2, params, ys, rv,cv,cp));
    if all(isfinite(g1p2_try(:))), g1p2 = g1p2_try; break; end
    scale2 = scale2/2;
end
if isempty(g1p2)
    P2_ok = false; names_p2 = {'NONFINITE-AFTER-5-RETRIES'};
else
    nlrows_p2 = find(any(abs(g1p2-g1ss) > 1e-9, 2))';
    names_p2  = arrayfun(@(r) eqname(M_,r), nlrows_p2, 'uni',0);
    lead_ok2  = max(abs(g1p2(:,2*n+1:3*n)),[],'all') < 1e-10;
    P2_ok = lead_ok2 && isequal(sort(names_p2), sort(NLSET));   % no endo x exo products exist -> new rows => FAIL
end

% ---- P3 (scoped nominal-block probe): +0.5 all three blocks on the 8 nominal-block vars ----
% A uniform 3-block perturbation zeroes every Delta-p~ AT the perturbed point, so the piQ row
% moves via the PRICE columns (d piQ / d p_i(t) = share(-1)/100), not the share columns -- a
% future "improvement" that perturbs a single block changes what is being tested; don't (closure 1.4).
p3_names_list = {'share_Qm_nom','share_Qnm_nom','share_Qnmk_nom','share_Qdw_nom','pQ_level_nm', ...
                  'p_Qm_level','p_Qg_level','p_Qdw_level'};
yp3 = ys;
for k = 1:numel(p3_names_list)
    ix = vidx(p3_names_list{k}); if ~isempty(ix), yp3(ix) = yp3(ix) + 0.5; end
end
g1p3 = full(au_pac.dynamic_g1([yp3;yp3;yp3], zeros(1,ne), params, ys, rv,cv,cp));
nlrows_p3 = find(any(abs(g1p3-g1ss) > 1e-9, 2))';
names_p3  = arrayfun(@(r) eqname(M_,r), nlrows_p3, 'uni',0);
P3_ok = isequal(sort(names_p3), sort({'piQ'}));

% ---- P4 (ag positive control, A-3): perturb share_Qag_nom ALONE by +0.5, all 3 blocks ----
yp4 = ys; ix_ag = vidx('share_Qag_nom');
if ~isempty(ix_ag), yp4(ix_ag) = yp4(ix_ag) + 0.5; end
g1p4 = full(au_pac.dynamic_g1([yp4;yp4;yp4], zeros(1,ne), params, ys, rv,cv,cp));
nlrows_p4 = find(any(abs(g1p4-g1ss) > 1e-9, 2))';
names_p4  = arrayfun(@(r) eqname(M_,r), nlrows_p4, 'uni',0);
if isempty(names_p4)
    P4_ok = false; p4_msg = 'ag fold-in absent: apply main-session edit E1 (DESIGN_SPEC_v2)';
elseif isequal(sort(names_p4), sort({'piQ'}))
    P4_ok = true;  p4_msg = 'OK';
else
    P4_ok = false; p4_msg = sprintf('unexpected P4 set: {%s}', strjoin(names_p4, ', '));
end

census_ok = ok && P1_ok && P2_ok && P3_ok && P4_ok;

% ============================================================================================
% W1.M11/M6: representative shock subset (headline set + eps_wdr per the closure-stress
% session's kappa_xq flag) at H=200 (unit-root-safe pin-convention horizon), sigma-framed.
% ============================================================================================
SUB = {'eps_i','eps_q_us','eps_pcom','eps_pQ_nm','eps_g','eps_tp','eps_cn','eps_tot_perm','eps_wdr'};
H = 200; NOISE = 1e-8;
stdv = sqrt(diag(M_.Sigma_e));
pk = @(z) z(find(abs(z)==max(abs(z)),1));

fo_ok = ok; newt_ok = ok; drift_ok = true; trans_ok = true; maxnewt = 0; maxdrift = 0; maxtrans = 0;
rows  = {}; rows2 = {}; ratios = struct();
Ylin1_epsi = [];   % captured for W1.M9
Ynl1_pcom = []; Ylin1_pcom = []; imp_pcom = NaN; j_pcom = [];   % captured for W1.M6

rows{end+1} = sprintf('%-14s %10s %12s %9s %9s %9s %s','shock','imp(1sig)','maxgap1','g10/g1','newtRes','drift','verdict');
rows2{end+1} = sprintf('%-14s %11s %12s %11s %11s %11s %11s %11s %11s %10s', ...
                        'shock','payload_pk','divisia_cum','A_pk','A_cum','B_pk','B_cum','C_pk','C_cum','trans_max');

for s = 1:numel(SUB)
    j = sidx(SUB{s}); if isempty(j) || stdv(j)==0, continue; end
    imp = stdv(j);

    % ---- W1.M4/M5: backsolve at tol=1e-12; Newton death is an evidence-preserving FAIL ----
    [Ynl1_raw,  mr1]  = backsolve(n,ne,ys,params,rv,cv,cp,j,imp,    H,T,R,1e-12);
    [Ynl10_raw, mr10] = backsolve(n,ne,ys,params,rv,cv,cp,j,10*imp, H,T,R,1e-12);
    newt = max(mr1,mr10); if isfinite(newt), maxnewt = max(maxnewt,newt); end
    if ~isfinite(newt) || newt >= 1e-10
        newt_ok = false;
        rows{end+1} = sprintf('%-14s %10.4g  NEWTON-FAIL (worst per-period residual maxres=%.3e; gate FAILS, remaining shocks still run)', SUB{s}, imp, newt); %#ok<AGROW>
        continue;   % M5: no error(); move to next shock, report survives
    end

    Ynl1  = Ynl1_raw  - ys;
    Ynl10 = Ynl10_raw - ys;
    Ylin1  = zeros(n,H); Ylin1(:,1) = R(:,j)*imp;    for t=2:H, Ylin1(:,t) =T*Ylin1(:,t-1);  end
    Ylin10 = zeros(n,H); Ylin10(:,1)= R(:,j)*10*imp; for t=2:H, Ylin10(:,t)=T*Ylin10(:,t-1); end
    G1 = Ynl1 - Ylin1; G10 = Ynl10 - Ylin10;

    [~, iv] = max(max(abs(G1),[],2));
    g1pk = pk(G1(iv,:)); g10pk = pk(G10(iv,:)); mg10 = max(abs(G10(:)));
    ratio = NaN; if abs(g1pk)>0, ratio = g10pk/g1pk; end
    ratios.(SUB{s}) = ratio;

    if mg10 < NOISE
        verd = 'OK(negl)';
    elseif ~isnan(ratio) && ratio>=80 && ratio<=120
        verd = 'OK(quad)';
    else
        verd = 'CHECK'; fo_ok = false;
    end

    % ---- W1.M8: standing unit-root drift row ----
    drift = max(abs(Ynl1(i_cyc,:) - Ynl1(i_nmlvl,:)));
    if drift > maxdrift, maxdrift = drift; end
    if drift >= 1e-6, drift_ok = false; end

    % ---- W1.M10: payload block, (A)/(B)/(C) decomposition, transcription identity ----
    [payload, Avec, Bvec, Cvec, divisia_cum, A_cum, B_cum, C_cum, trans_max] = payload_decomp(Ynl1, Ylin1, idxs, wts, H);
    if trans_max > maxtrans, maxtrans = trans_max; end
    if ~(trans_max < 1e-10), trans_ok = false; end
    payload_peak = pk(payload); A_peak = pk(Avec); B_peak = pk(Bvec); C_peak = pk(Cvec);

    rows{end+1}  = sprintf('%-14s %10.4g %12.3e %9.1f %9.1e %9.1e %s', SUB{s}, imp, max(abs(G1(:))), ratio, newt, drift, verd); %#ok<AGROW>
    rows2{end+1} = sprintf('%-14s %11.3e %12.3e %11.3e %11.3e %11.3e %11.3e %11.3e %11.3e %10.2e', ...
                            SUB{s}, payload_peak, divisia_cum, A_peak, A_cum, B_peak, B_cum, C_peak, C_cum, trans_max); %#ok<AGROW>

    if strcmp(SUB{s}, 'eps_i'),    Ylin1_epsi = Ylin1; end
    if strcmp(SUB{s}, 'eps_pcom'), Ynl1_pcom = Ynl1; Ylin1_pcom = Ylin1; imp_pcom = imp; j_pcom = j; end
end

% ============================================================================================
% W1.M6 -- floor measurement (measured, not assumed): unit roots integrate Newton error without
% decay, so the negligibility threshold NOISE must be validated against a measured floor.
% eps_pcom is the largest measured payload (established prior runs) -- re-run it at tol=1e-14.
% ============================================================================================
fl = NaN; floor_ok = false;
if ~isempty(Ynl1_pcom)
    [Ynl1_pcom_fine_raw, mr_fine] = backsolve(n,ne,ys,params,rv,cv,cp,j_pcom,imp_pcom,H,T,R,1e-14);
    if isfinite(mr_fine) && mr_fine < 1e-10
        Ynl1_pcom_fine = Ynl1_pcom_fine_raw - ys;
        gap1_coarse = Ynl1_pcom     - Ylin1_pcom;
        gap1_fine   = Ynl1_pcom_fine - Ylin1_pcom;
        fl = max(abs(gap1_coarse(:) - gap1_fine(:)));
        floor_ok = (NOISE >= 10*fl);
    end
end

% ============================================================================================
% W1.M9 -- linear-arm-vs-production cross-check: ties the gate's bespoke backward decision rule
% (T,R) to Dynare's own stoch_simul(order=1, irf=200) IRFs for eps_i.
% ============================================================================================
linirf_ok = false; linirf_max = NaN;
if ~isempty(Ylin1_epsi) && isfield(oo_,'irfs')
    linirf_max = 0; nfound = 0;
    for v = {'piQ','pQ_level','yhat_au'}
        iv2 = vidx(v{1}); fn = [v{1} '_eps_i'];
        if ~isempty(iv2) && isfield(oo_.irfs, fn)
            nfound = nfound + 1;
            opv = reshape(oo_.irfs.(fn)(1:H), 1, H);
            diffv = max(abs(Ylin1_epsi(iv2,1:H) - opv));
            linirf_max = max(linirf_max, diffv);
        end
    end
    linirf_ok = (nfound == 3) && (linirf_max < 1e-9);   % ALL THREE must be present (spec M9): a missing field is a silent weakening, not a pass
end

% ============================================================================================
% W1.M12 -- permanent-ToT SCENARIO (band-exempt, dual percent/sigma labelled). NOT an IRF; NOT
% comparable to CURRENT_IRF_PINS.
% ============================================================================================
scen_lines = {};
j_tot = sidx('eps_tot_perm');
if ~isempty(j_tot) && stdv(j_tot) > 0
    sigma_tot = stdv(j_tot);
    [Ynl_scn_raw, mr_scn] = backsolve(n,ne,ys,params,rv,cv,cp,j_tot,10.0,H,T,R,1e-12);
    scen_newt_ok = isfinite(mr_scn) && mr_scn < 1e-10;
    scen_lines{end+1} = '--- NONLINEAR DETERMINISTIC SCENARIO: permanent +10% ToT ---';
    scen_lines{end+1} = sprintf(['impulse: eps_tot_perm = +10.0 raw  (= 10%% permanent commodity-price level; ' ...
                                  '= %.1f sigma at the compiled stderr %.4g, printed live)  -- NOT an IRF; ' ...
                                  'NOT comparable to CURRENT_IRF_PINS'], 10.0/sigma_tot, sigma_tot);
    if scen_newt_ok
        Ynl_scn  = Ynl_scn_raw - ys;
        Ylin_scn = zeros(n,H); Ylin_scn(:,1) = R(:,j_tot)*10.0; for t=2:H, Ylin_scn(:,t)=T*Ylin_scn(:,t-1); end
        [payload_scn, Avec_scn, Bvec_scn, Cvec_scn, divisia_cum_scn, A_cum_scn, B_cum_scn, C_cum_scn, trans_max_scn] = ...
            payload_decomp(Ynl_scn, Ylin_scn, idxs, wts, H);
        payload_scn_peak = pk(payload_scn);
        A_peak_scn = pk(Avec_scn); B_peak_scn = pk(Bvec_scn); C_peak_scn = pk(Cvec_scn);
        scen_ratio = NaN; if isfield(ratios,'eps_tot_perm'), scen_ratio = ratios.eps_tot_perm; end
        payload_1sig_est = payload_scn_peak * (sigma_tot/10.0)^2;
        scen_lines{end+1} = sprintf('scenario payload peak = %.4e   divisia_cum(H) = %.4e   trans_max = %.2e', ...
                                     payload_scn_peak, divisia_cum_scn, trans_max_scn);
        scen_lines{end+1} = sprintf('1-sigma-equivalent conversion: payload_scn * (sigma/10)^2 = %.4e   (sigma=%.4g)', ...
                                     payload_1sig_est, sigma_tot);
        scen_lines{end+1} = sprintf(['measured quadratic ratio (standard 10x/1x arms, eps_tot_perm) = %.1f  ' ...
                                      '[evidence the quadratic law holds at moderate amplitude]'], scen_ratio);
        scen_lines{end+1} = sprintf('A_pk=%.4e A_cum=%.4e  B_pk=%.4e B_cum=%.4e  C_pk=%.4e C_cum=%.4e', ...
                                     A_peak_scn, A_cum_scn, B_peak_scn, B_cum_scn, C_peak_scn, C_cum_scn);
    else
        % A divergence here is a reported SCENARIO outcome; newt_ok (standard arms) UNTOUCHED --
        % the scenario is exempt from the quadratic band, which a 200sigma impulse would fail by
        % design via cubic terms.
        scen_lines{end+1} = sprintf(['NEWTON-FAIL at scenario amplitude (maxres=%.3e) -- reported scenario ' ...
                                      'outcome, standard-arm newt_ok UNTOUCHED (scenario is band-exempt)'], mr_scn);
    end
else
    scen_lines{end+1} = 'eps_tot_perm not found / zero-stderr in this build -- scenario skipped';
end

% ============================================================================================
% verdict + report (W1.M13)
% ============================================================================================
gate_ok = ok && backward_ok && ss_ok && census_ok && newt_ok && fo_ok && floor_ok && drift_ok && linirf_ok && trans_ok;
gs = 'FAIL'; if gate_ok, gs = 'PASS'; end

dims_txt = sprintf('%d endo (incl. preprocessor aux vars; 410 original convention per CLAUDE.md) / %d exo / %d param', n, ne, np);

L = {};
L{end+1} = '========== au_pac NONLINEAR-PATH gate (REGIME=0) ==========';
L{end+1} = sprintf('timestamp=%s  REGIME=0  %s', datestr(now), dims_txt);
L{end+1} = sprintf('live params: w_qn_nm=%.6g  pi_ss_au=%.6g   |   1/rcond(J0ss)=%.6g (rcond=%.3e)', wts.qn_nm, wts.pi_ss, rcond_inv, rc);
L{end+1} = sprintf('ran=%d  backward(max|Jp1|<1e-10)=%d', ok, backward_ok);
L{end+1} = sprintf('max|static resid @ dr.ys| = %.3e  [< 1e-6; assert_ss_resid, C5]  ss_ok=%d', ss_maxres, ss_ok);
L{end+1} = '';
L{end+1} = '---- census (W1.M2/M3): NLSET = {piQ, ln_QN_nm, u_meas_bev} ----';
L{end+1} = sprintf('EXPECT_NLROWS = %d (informational; NL_ROWS env override active: %d)', EXPECT_NLROWS, ~isempty(getenv('NL_ROWS')));
L{end+1} = 'P1 (full-vector random probe, 2 scales x 2 draws, rng(20260803)):';
for kk = 1:numel(P1_results)
    r_ = P1_results{kk};
    st = 'MISMATCH'; if isfield(r_,'ok') && r_.ok, st = 'MATCH'; end
    L{end+1} = sprintf('  scale0=%.3g draw=%d scale_used=%.3g  set={%s}  [%s]', ...
                        r_.scale0, r_.draw, r_.scale_used, strjoin(r_.names, ', '), st);
end
st2 = 'MISMATCH'; if P2_ok, st2 = 'MATCH'; end
L{end+1} = sprintf('P2 (endo x exo, scale=0.1): set={%s}  [%s]', strjoin(names_p2, ', '), st2);
st3 = 'MISMATCH'; if P3_ok, st3 = 'MATCH'; end
L{end+1} = sprintf('P3 (scoped nominal-block, +0.5 all blocks): set={%s}  [expect {piQ}]  [%s]', strjoin(names_p3, ', '), st3);
L{end+1} = sprintf('P4 (ag positive control, +0.5 share_Qag_nom): set={%s}  [expect {piQ}]  [%s]', strjoin(names_p4, ', '), p4_msg);
L{end+1} = sprintf('census_ok = %d', census_ok);
L{end+1} = '';
L{end+1} = sprintf('floor measurement (W1.M6, eps_pcom, tol 1e-12 vs 1e-14): fl=%.3e  NOISE=%.1e  NOISE>=10*fl => %d', fl, NOISE, floor_ok);
L{end+1} = sprintf('unit-root drift (W1.M8, max_t|pQ_level_nm_cyc - pQ_level_nm| over all SUB shocks) = %.3e  [< 1e-6 => %d]', maxdrift, drift_ok);
L{end+1} = sprintf('lin-arm vs oo_.irfs (W1.M9, eps_i, {piQ,pQ_level,yhat_au}) max diff = %.3e  [< 1e-9 => %d]', linirf_max, linirf_ok);
L{end+1} = sprintf('transcription identity (W1.M10, all SUB shocks) max = %.3e  [< 1e-10 => %d]', maxtrans, trans_ok);
L{end+1} = sprintf('max Newton residual (subset) = %.1e   [< 1e-10 => %d]', maxnewt, newt_ok);
L{end+1} = sprintf('first-order agreement (all subset shocks OK) = %d', fo_ok);
L{end+1} = '';
L = [L, rows];
L{end+1} = '';
L{end+1} = '---- payload / (A)/(B)/(C) decomposition (W1.M10; A=base wedge, B=disclosed 1st-order omission, C=recentring leak) ----';
L = [L, rows2];
L{end+1} = '';
L = [L, scen_lines];
L{end+1} = '';
L{end+1} = sprintf(['NL GATE: ran=%d backward=%d ss=%d census=%d newt=%d firstorder=%d floor=%d drift=%d ' ...
                     'linirf=%d trans=%d  => %s'], ...
                    ok, backward_ok, ss_ok, census_ok, newt_ok, fo_ok, floor_ok, drift_ok, linirf_ok, trans_ok, gs);
L{end+1} = '===========================================================';
txt = strjoin(L,'\n'); fprintf('\n%s\n', txt);
fid=fopen('gates/check_nl_report.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);

assert(gate_ok, ['check_nl GATE FAILED: ran=%d backward=%d ss=%d census=%d newt=%d firstorder=%d floor=%d ' ...
                  'drift=%d linirf=%d trans=%d'], ...
       ok, backward_ok, ss_ok, census_ok, newt_ok, fo_ok, floor_ok, drift_ok, linirf_ok, trans_ok);
fprintf('check_nl GATE PASSED.\n');

% ===================== local functions =====================
function [Y, maxres] = backsolve(n,ne,ys,params,rv,cv,cp,j,imp,H,T,R,tol)
% W1.M4: tol is now a required argument (callers pass 1e-12; the M6 floor measurement passes
% 1e-14); maxit raised 12->25; the reported residual is the POST-update value at the accepted
% yt (numerics-N3 off-by-one fix -- the old code reported the PRE-update residual whenever
% maxit was exhausted); non-finite Newton iterates abort the shock immediately with
% maxres=Inf (caller/M5 turns this into an evidence-preserving per-shock FAIL, never error()).
    maxit = 25;
    Y = repmat(ys,1,H); maxres = 0;
    for t=1:H
        x = zeros(1,ne); if t==1, x(j)=imp; end
        if t==1, ylag = ys; else, ylag = Y(:,t-1); end
        yt = ys + T*(ylag-ys); if t==1, yt = yt + R(:,j)*imp; end
        if any(~isfinite(yt)), maxres = Inf; Y(:,t:end) = NaN(n, H-t+1); return; end
        for it=1:maxit
            r = au_pac.dynamic_resid([ylag; yt; ys], x, params, ys);
            if max(abs(r)) < tol, break; end
            g1 = full(au_pac.dynamic_g1([ylag; yt; ys], x, params, ys, rv,cv,cp));
            yt = yt - g1(:,n+1:2*n) \ r;
            if any(~isfinite(yt)), maxres = Inf; Y(:,t:end) = NaN(n, H-t+1); return; end
        end
        r = au_pac.dynamic_resid([ylag; yt; ys], x, params, ys);   % off-by-one fix: evaluate ONCE at the accepted yt
        rfin = max(abs(r));
        maxres = max(maxres, rfin); Y(:,t) = yt;
    end
end

function [payload, Avec, Bvec, Cvec, divisia_cum, A_cum, B_cum, C_cum, trans_max] = payload_decomp(Ynl1, Ylin1, idx, w, H)
% W1.M10: recentred Divisia payload transcribed from the E1 .mod text, plus the (A)/(B)/(C)
% decomposition against the exact five-sector Divisia (DESIGN_SPEC_v2 Sec.0.4). Every input is
% already a DEVIATION path (ys subtracted upstream) -- never subtract pi_ss_au here (Sec.0.2).
    pQlvl = Ynl1(idx.pQ,:);   pQlin = Ylin1(idx.pQ,:);
    p_nm  = Ynl1(idx.pQnm,:); p_m  = Ynl1(idx.pQm,:); p_g = Ynl1(idx.pQg,:); p_dw = Ynl1(idx.pQdw,:);
    s_nm  = Ynl1(idx.snm,:);  s_ag = Ynl1(idx.sag,:); s_m = Ynl1(idx.sm,:);
    s_nmk = Ynl1(idx.snmk,:); s_dw = Ynl1(idx.sdw,:); s_va = Ynl1(idx.svasum,:);
    piQnl = Ynl1(idx.piQ,:);  piQlin = Ylin1(idx.piQ,:);

    payload = zeros(1,H); Avec = zeros(1,H); Bvec = zeros(1,H); Cvec = zeros(1,H); trvec = zeros(1,H);
    for t = 2:H
        DpQ   = pQlvl(t) - pQlvl(t-1);
        Dp_nm = p_nm(t)  - p_nm(t-1);
        Dp_m  = p_m(t)   - p_m(t-1);
        Dp_g  = p_g(t)   - p_g(t-1);
        Dp_dw = p_dw(t)  - p_dw(t-1);

        payload(t) = (1/100)*( (s_nm(t-1)+s_ag(t-1))*(Dp_nm-DpQ) ...
                             +  s_m(t-1)             *(Dp_m -DpQ) ...
                             +  s_nmk(t-1)           *(Dp_g -DpQ) ...
                             +  s_dw(t-1)            *(Dp_dw-DpQ) );
        Avec(t) = (w.qn_nm + w.qn_ag - w.pq_nm)*Dp_nm + (w.qn_m - w.pq_m)*Dp_m;
        Bvec(t) = (w.pi_ss/100) * s_va(t-1);
        Cvec(t) = (1/100) * s_va(t-1) * DpQ;

        pQgap    = pQlvl(t)   - pQlin(t);
        pQgap_m1 = pQlvl(t-1) - pQlin(t-1);
        trvec(t) = abs( (piQnl(t)-piQlin(t)) - ((pQgap-pQgap_m1) + payload(t)) );
    end
    divisia_cum = sum(payload); A_cum = sum(Avec); B_cum = sum(Bvec); C_cum = sum(Cvec);
    trans_max = max(trvec);
end

function nm = eqname(M_, rr)
    nm = sprintf('eq#%d', rr);
    if isfield(M_,'equations_tags') && ~isempty(M_.equations_tags)
        et = M_.equations_tags;
        for q = 1:size(et,1)
            if isequal(et{q,1}, rr) && strcmp(et{q,2}, 'name'), nm = et{q,3}; return; end
        end
    end
end
