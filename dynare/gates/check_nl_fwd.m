% check_nl_fwd.m -- FORWARD-regime nonlinear-PATH GATE (F-B). The forward counterpart of check_nl.m.
% Asserts that the nonlinear PERFECT-FORESIGHT solve (FR-BDF's MCE method, wp736 p.117) of a forward
% regime is correct and agrees with the order-1 forward solution to FIRST order:
%   - the model is FORWARD (max|lead Jac| > 1e-10);
%   - nonlinear-Jacobian-row NAMED SET == NLSET (2026-08-03: {piQ, ln_QN_nm, u_meas_bev}; census
%     history 1->2->3, same as check_nl.m -- see that file's header for the full rationale);
%   - the stacked-time Newton CONVERGES for every subset shock;
%   - the LINEAR PF path (1st Newton step) matches Dynare's BK IRF (oo_.irfs) for fast-reverting vars
%     (harness-correctness: the bespoke stacked solver == Dynare's saddle-path solution);
%   - nl-PF vs lin-PF gap is 2nd-order (quadratic 10x/1x), no first-order discrepancy.
%
% SCOPE (DESIGN_SPEC_v2 W1.M14): this gate carries the census (via the same NLSET mechanism as
% check_nl.m) and the full-vector P1 probe, but NOT the piQ payload/(A)/(B)/(C) decomposition or
% the permanent-ToT scenario block -- those are a REGIME=0 production-side diagnostic; this
% forward gate's job is census correctness + perfect-foresight correctness only.
%
% REGIME via env (default 2=HYBRID; set 1 for full-MCE). Run BOTH regimes (register battery).
% Run:  REGIME=2 /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_nl_fwd"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
reg = getenv('REGIME'); if isempty(reg), reg = '2'; end

% ---- W1.M14: same named-census mechanism as check_nl.m (2 -> 3 rows) ----
NLSET = {'piQ','ln_QN_nm','u_meas_bev'};   % the complete census (2026-08-03; two independent mechanical scans)
EXPECT_NLROWS = numel(NLSET);
e = getenv('NL_ROWS'); if ~isempty(e), EXPECT_NLROWS = str2double(e); end   % legacy override retained; NOT an allowlist

ok = true;
try, eval(['dynare au_pac.mod -DREGIME=' reg ' nograph']); catch ME, ok=false; fprintf('[check_nl_fwd] dynare threw: %s\n', ME.message); end
rtag = sprintf('R%s', reg);

n  = M_.endo_nbr; ne = M_.exo_nbr;
ys = oo_.dr.ys; params = M_.params;
rv = M_.dynamic_g1_sparse_rowval; cv = M_.dynamic_g1_sparse_colval; cp = M_.dynamic_g1_sparse_colptr;
vidx = @(v) find(strcmp(M_.endo_names,v),1); sidx = @(s) find(strcmp(M_.exo_names,s),1);

ss_maxres = NaN; ss_ok = ok;
if ok
    ss_maxres = assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'check_nl_fwd', 'assert', false);   % C5: folded into gate_ok below
    ss_ok = ss_maxres < 1e-6;
end

g1ss = full(au_pac.dynamic_g1([ys;ys;ys], zeros(1,ne), params, ys, rv,cv,cp));
A = sparse(g1ss(:,1:n)); B = sparse(g1ss(:,n+1:2*n)); C = sparse(g1ss(:,2*n+1:3*n));
forward_ok = ok && (max(abs(g1ss(:,2*n+1:3*n)),[],'all') > 1e-10);

% ---- W1.M14: P1 full-vector random census probe (same mechanism as check_nl.m; scope here is
% census + PF correctness only -- no P2/P3/P4, no payload/scenario). NOTE: the N5 lead-check
% used in check_nl.m does not apply here -- this gate's model IS forward (forward_ok above
% requires a large lead Jacobian by construction), so a near-zero-lead assertion would be a
% category error, not a nonlinearity check. The OLD scoped pn/pd probe needed ASYMMETRIC
% ln_K_nm/ln_N_eff deltas because the CES depends on the DIFFERENCE K-N; a uniform delta left
% the CES row undetected. The random full-vector probe moves K-N generically -- do not replace
% it with a hand-picked list again. ----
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
        this_ok   = isequal(sort(names_p1), sort(NLSET));
        if ~this_ok, P1_ok = false; end
        P1_results{end+1} = struct('scale0',scales0(si),'draw',draw,'scale_used',scale, ...
                                    'names',{names_p1},'ok',this_ok); %#ok<AGROW>
    end
end
nlrows_ok = ok && P1_ok;

H = 120; NOISE = 1e-8; stdv = sqrt(diag(M_.Sigma_e));
Jss = build_Jss(A,B,C,H); dJ = decomposition(Jss);

% --- BK cross-check: lin-PF vs oo_.irfs for eps_i, fast-reverting vars ---
bk_ok = ok; bkmax = NaN;
ji = sidx('eps_i');
if ~isempty(ji) && isfield(oo_,'irfs')
    [~, Ylin] = pf_qn(n,ne,ys,params,rv,cv,cp,ji,stdv(ji),H,dJ);
    bkmax = 0;
    for v = {'yhat_au','piQ','pi_c'}
        iv = vidx(v{1}); fn=[v{1} '_eps_i'];
        if ~isempty(iv) && isfield(oo_.irfs,fn)
            lp = Ylin(iv,:)-ys(iv); op = oo_.irfs.(fn)(1:H)';
            pk=@(z) z(find(abs(z)==max(abs(z)),1));
            if abs(pk(op))>1e-9, bkmax = max(bkmax, abs(pk(lp)-pk(op))/abs(pk(op))); end
        end
    end
    % harness-correctness check: a BROKEN stacked solver mismatches Dynare's BK by 50%+; finite-H (=120)
    % truncation on full-MCE's slow forward jumpers reaches ~2%, so 5% cleanly separates the two.
    bk_ok = ok && (bkmax < 0.05);
end

% --- representative shock subset: PF solve, gap quadratic + convergence ---
SUB = {'eps_i','eps_q_us','eps_pcom','eps_pQ_nm','eps_g','eps_tp','eps_cn','eps_tot_perm'};
fo_ok = ok; conv_ok = ok; maxnewt = 0; rows = {};
rows{end+1} = sprintf('%-14s %12s %-12s %9s %9s %s','shock','maxgap1std','(var)','g10/g1','newtRes','verdict');
for s = 1:numel(SUB)
    j = sidx(SUB{s}); if isempty(j) || stdv(j)==0, continue; end
    imp = stdv(j);
    [Ynl1,  Ylin1,  mr1]  = pf_qn(n,ne,ys,params,rv,cv,cp,j,imp,    H,dJ);
    [Ynl10, Ylin10, mr10] = pf_qn(n,ne,ys,params,rv,cv,cp,j,10*imp, H,dJ);
    G1 = (Ynl1-Ylin1); G10 = (Ynl10-Ylin10);
    [mg1, iv] = max(max(abs(G1),[],2));
    pk = @(z) z(find(abs(z)==max(abs(z)),1));
    g1pk = pk(G1(iv,:)); g10pk = pk(G10(iv,:));
    ratio = NaN; if abs(g1pk)>0, ratio = g10pk/g1pk; end
    newt = max(mr1,mr10); maxnewt = max(maxnewt,newt);
    if newt >= 1e-9, conv_ok = false; end
    if mg1 < NOISE,                                  verd='OK(negl)';
    elseif ~isnan(ratio) && ratio>=80 && ratio<=120, verd='OK(quad)';
    else,                                            verd='CHECK'; fo_ok=false; end
    rows{end+1} = sprintf('%-14s %12.3e %-12s %9.1f %9.1e %s', SUB{s}, mg1, ['(' M_.endo_names{iv} ')'], ratio, newt, verd);
end

gate_ok = ok && forward_ok && ss_ok && nlrows_ok && conv_ok && bk_ok && fo_ok;
gs = 'FAIL'; if gate_ok, gs='PASS'; end
L = {};
L{end+1} = sprintf('========== au_pac FORWARD nonlinear-PF gate (%s) ==========', rtag);
L{end+1} = sprintf('ran=%d  forward(max|Jp1|>1e-10)=%d  nsfwrd=%d', ok, forward_ok, M_.nsfwrd);
L{end+1} = sprintf('max|static resid @ dr.ys| = %.3e  [< 1e-6; assert_ss_resid, C5]  ss_ok=%d', ss_maxres, ss_ok);
L{end+1} = '';
L{end+1} = sprintf('census (W1.M14): NLSET = {%s}  (EXPECT_NLROWS=%d, legacy count knob, informational)', strjoin(NLSET, ', '), EXPECT_NLROWS);
L{end+1} = 'P1 (full-vector random probe, 2 scales x 2 draws, rng(20260803)):';
for kk = 1:numel(P1_results)
    r_ = P1_results{kk};
    st = 'MISMATCH'; if isfield(r_,'ok') && r_.ok, st = 'MATCH'; end
    L{end+1} = sprintf('  scale0=%.3g draw=%d scale_used=%.3g  set={%s}  [%s]', ...
                        r_.scale0, r_.draw, r_.scale_used, strjoin(r_.names, ', '), st);
end
L{end+1} = sprintf('nlrows_ok (every P1 combo matches NLSET) = %d', nlrows_ok);
L{end+1} = '';
L{end+1} = sprintf('PF Newton converges (subset, max res) = %.1e  [< 1e-9 => %d]', maxnewt, conv_ok);
L{end+1} = sprintf('lin-PF vs Dynare BK (oo_.irfs) max rel diff = %.2e  [< 5%% => %d]', bkmax, bk_ok);
L{end+1} = sprintf('first-order agreement (subset gap quadratic) = %d', fo_ok);
L{end+1} = '';
L = [L, rows];
L{end+1} = '';
L{end+1} = sprintf('NL-FWD GATE: ran=%d forward=%d ss=%d nlmatch=%d conv=%d bk=%d firstorder=%d  => %s', ok, forward_ok, ss_ok, nlrows_ok, conv_ok, bk_ok, fo_ok, gs);
L{end+1} = '==========================================================';
txt = strjoin(L,'\n'); fprintf('\n%s\n', txt);
% W1.M14 drive-by CWD fix: was writing bare 'check_nl_fwd_report_%s.txt' (lands in dynare/,
% violating the CWD=dynare/ write-prefix doctrine) -- now prefixed 'gates/...' like check_nl.m.
fid=fopen(sprintf('gates/check_nl_fwd_report_%s.txt',rtag),'w'); fprintf(fid,'%s\n',txt); fclose(fid);
assert(gate_ok, 'check_nl_fwd GATE FAILED (%s): forward=%d ss=%d nlmatch=%d conv=%d bk=%d firstorder=%d', rtag, forward_ok, ss_ok, nlrows_ok, conv_ok, bk_ok, fo_ok);
fprintf('check_nl_fwd GATE PASSED (%s).\n', rtag);

% ===================== local functions =====================
function Jss = build_Jss(A,B,C,H)
    sub = spdiags(ones(H,1),-1,H,H); sup = spdiags(ones(H,1),1,H,H);
    Jss = kron(speye(H),B) + kron(sub,A) + kron(sup,C);
end
function [Y, Ylin, maxres] = pf_qn(n,ne,ys,params,rv,cv,cp,j,imp,H,dJ)
    X = zeros(H,ne); X(1,j) = imp;
    R0 = stacked_resid(repmat(ys,1,H), ys, X, n, params, H);
    Ylin = repmat(ys,1,H) - reshape(dJ \ R0, n, H);
    Y = Ylin; maxres = max(abs(R0));
    for it = 1:30
        R = stacked_resid(Y, ys, X, n, params, H);
        maxres = max(abs(R)); if maxres < 1e-10, break; end
        Y = Y - reshape(dJ \ R, n, H);
    end
end
function R = stacked_resid(Y, ys, X, n, params, H)
    R = zeros(n*H,1);
    for t = 1:H
        if t==1, ylag = ys; else, ylag = Y(:,t-1); end
        if t==H, ylead = ys; else, ylead = Y(:,t+1); end
        R((t-1)*n+(1:n)) = au_pac.dynamic_resid([ylag; Y(:,t); ylead], X(t,:), params, ys);
    end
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
