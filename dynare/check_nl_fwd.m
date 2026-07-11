% check_nl_fwd.m -- FORWARD-regime nonlinear-PATH GATE (F-B). The forward counterpart of check_nl.m.
% Asserts that the nonlinear PERFECT-FORESIGHT solve (FR-BDF's MCE method, wp736 p.117) of a forward
% regime is correct and agrees with the order-1 forward solution to FIRST order:
%   - the model is FORWARD (max|lead Jac| > 1e-10);
%   - nonlinear-Jacobian-row count == EXPECT_NLROWS (=2: piQ + ln_QN_nm; override env NL_ROWS);
%   - the stacked-time Newton CONVERGES for every subset shock;
%   - the LINEAR PF path (1st Newton step) matches Dynare's BK IRF (oo_.irfs) for fast-reverting vars
%     (harness-correctness: the bespoke stacked solver == Dynare's saddle-path solution);
%   - nl-PF vs lin-PF gap is 2nd-order (quadratic 10x/1x), no first-order discrepancy.
%
% REGIME via env (default 2=HYBRID; set 1 for full-MCE).  NL_ROWS via env (default 2).
% Run:  REGIME=2 /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_nl_fwd"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
reg = getenv('REGIME'); if isempty(reg), reg = '2'; end
EXPECT_NLROWS = 2; e = getenv('NL_ROWS'); if ~isempty(e), EXPECT_NLROWS = str2double(e); end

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

% --- linearity audit (asymmetric K/N perturbation; expect piQ + ln_QN_nm) ---
yp = ys;
pn = {'share_Qm_nom','share_Qnm_nom','share_Qnmk_nom','share_Qdw_nom','pQ_level_nm','p_Qm_level', ...
      'p_Qg_level','p_Qdw_level','ln_K_nm','ln_N_eff'};
pdv = 0.5*ones(1,numel(pn)); pdv(end-1)=+0.6; pdv(end)=-0.4;
for k=1:numel(pn), ix=vidx(pn{k}); if ~isempty(ix), yp(ix)=yp(ix)+pdv(k); end; end
g1p = full(au_pac.dynamic_g1([yp;yp;yp], zeros(1,ne), params, ys, rv,cv,cp));
nlrows = find(any(abs(g1p-g1ss) > 1e-9, 2))';
nlnames = strjoin(arrayfun(@(r) eqname(M_,r), nlrows, 'uni',0), ', ');
nlrows_ok = ok && (numel(nlrows) == EXPECT_NLROWS);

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
mt = 'MISMATCH'; if nlrows_ok, mt='MATCH'; end
L = {};
L{end+1} = sprintf('========== au_pac FORWARD nonlinear-PF gate (%s) ==========', rtag);
L{end+1} = sprintf('ran=%d  forward(max|Jp1|>1e-10)=%d  nsfwrd=%d', ok, forward_ok, M_.nsfwrd);
L{end+1} = sprintf('max|static resid @ dr.ys| = %.3e  [< 1e-6; assert_ss_resid, C5]  ss_ok=%d', ss_maxres, ss_ok);
L{end+1} = sprintf('nonlinear Jacobian rows = %d  [%s]   [expect %d: %s]', numel(nlrows), nlnames, EXPECT_NLROWS, mt);
L{end+1} = sprintf('PF Newton converges (subset, max res) = %.1e  [< 1e-9 => %d]', maxnewt, conv_ok);
L{end+1} = sprintf('lin-PF vs Dynare BK (oo_.irfs) max rel diff = %.2e  [< 5%% => %d]', bkmax, bk_ok);
L{end+1} = sprintf('first-order agreement (subset gap quadratic) = %d', fo_ok);
L{end+1} = '';
L = [L, rows];
L{end+1} = '';
L{end+1} = sprintf('NL-FWD GATE: ran=%d forward=%d ss=%d nlmatch=%d conv=%d bk=%d firstorder=%d  => %s', ok, forward_ok, ss_ok, nlrows_ok, conv_ok, bk_ok, fo_ok, gs);
L{end+1} = '==========================================================';
txt = strjoin(L,'\n'); fprintf('\n%s\n', txt);
fid=fopen(sprintf('check_nl_fwd_report_%s.txt',rtag),'w'); fprintf(fid,'%s\n',txt); fclose(fid);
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
