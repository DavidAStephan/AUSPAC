% check_nl.m -- NONLINEAR-PATH GATE for the REGIME=0 production AUSPAC (P-B of the nonlinear-solve
% promotion; NEXT_SESSION_genuine_nonlinear_CES_2026-06-18.md §9.6/§9.8).  Asserts that the exact
% nonlinear backward solve (the FR-BDF-style reporting path, wp736 p.117) AGREES with the order-1
% decision rule to FIRST order, diverging ONLY by genuine 2nd-order terms, that every period's
% Newton solve CONVERGES, and that the model's nonlinearity count is the EXPECTED value.  This is
% the safety net for the CES rewrite (P-C): a first-order discrepancy (gap not scaling
% quadratically), a Newton-convergence failure, or an unexpected new/lost nonlinear equation => FAIL.
%
% EXPECT_NLROWS = # of nonlinear dynamic-Jacobian rows. Was 1 (the Divisia piQ reweighting) before
% the CES aggregator rewrite (P-C); P-C landed (see check_nl_fwd.m, its forward-regime counterpart,
% which was correctly bumped to 2) but this REGIME=0 gate's default was never updated to match --
% exactly the stale-default drift AUDIT_FINDINGS.md Finding 5 flagged (2026-07-11, C5 fix): running
% this gate with its documented/shipped default FAILED (observed nlrows=2: piQ + ln_QN_nm) even
% though the model itself is fine. Corrected to 2 (piQ + ln_QN_nm), matching check_nl_fwd.m and
% current reality. Override via env NL_ROWS.
%
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_nl"
% PASS = "check_nl GATE PASSED." exit 0.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
EXPECT_NLROWS = 2;
e = getenv('NL_ROWS'); if ~isempty(e), EXPECT_NLROWS = str2double(e); end

ok = true;
try
    dynare au_pac.mod -DREGIME=0 nograph
catch ME
    ok = false; fprintf('[check_nl] dynare threw: %s\n', ME.message);
end

n  = M_.endo_nbr; ne = M_.exo_nbr;
ys = oo_.dr.ys; params = M_.params;
rv = M_.dynamic_g1_sparse_rowval; cv = M_.dynamic_g1_sparse_colval; cp = M_.dynamic_g1_sparse_colptr;
vidx = @(v) find(strcmp(M_.endo_names,v),1);
sidx = @(s) find(strcmp(M_.exo_names,s),1);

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

% --- linearity audit: count nonlinear (state-dependent) dynamic-Jacobian rows ---
yp = ys;
pn = {'share_Qm_nom','share_Qnm_nom','share_Qnmk_nom','share_Qdw_nom','pQ_level_nm','p_Qm_level', ...
      'p_Qg_level','p_Qdw_level','ln_K_nm','ln_N_eff'};
% ASYMMETRIC deltas: the CES depends on the DIFFERENCE (ln_K_nm - ln_N_eff); a UNIFORM +0.5 on both leaves
% that difference (hence the CES Jacobian row) UNCHANGED => the nonlinearity goes UNDETECTED. Perturb
% ln_K_nm/ln_N_eff in OPPOSITE directions so z=K-N moves; shares/prices keep +0.5 (piQ row).
pd = 0.5*ones(1,numel(pn)); pd(end-1)=+0.6; pd(end)=-0.4;   % last two entries = ln_K_nm, ln_N_eff
for k=1:numel(pn), ix=vidx(pn{k}); if ~isempty(ix), yp(ix)=yp(ix)+pd(k); end; end
g1p = full(au_pac.dynamic_g1([yp;yp;yp], zeros(1,ne), params, ys, rv,cv,cp));
nlrows = find(any(abs(g1p-g1ss) > 1e-9, 2))';
nlnames = strjoin(arrayfun(@(r) eqname(M_,r), nlrows, 'uni',0), ', ');
nlrows_ok = ok && (numel(nlrows) == EXPECT_NLROWS);

% --- representative shock subset: headline 6 (regen convention) + the 3 that exercise the
%     piQ reweighting hardest (commodity/external) + the permanent ToT shock ---
SUB = {'eps_i','eps_q_us','eps_pcom','eps_pQ_nm','eps_g','eps_tp','eps_cn','eps_tot_perm'};
H = 120; NOISE = 1e-8;
stdv = sqrt(diag(M_.Sigma_e));
fo_ok = ok; newt_ok = ok; maxnewt = 0; rows = {};
rows{end+1} = sprintf('%-14s %12s %-12s %9s %9s %s','shock','maxgap1std','(var)','g10/g1','newtRes','verdict');
for s = 1:numel(SUB)
    j = sidx(SUB{s}); if isempty(j) || stdv(j)==0, continue; end
    imp = stdv(j);
    [Ynl1,  mr1]  = backsolve(n,ne,ys,params,rv,cv,cp,j,imp,    H,T,R); Ynl1  = Ynl1  - ys;
    [Ynl10, mr10] = backsolve(n,ne,ys,params,rv,cv,cp,j,10*imp, H,T,R); Ynl10 = Ynl10 - ys;
    Ylin1  = zeros(n,H); Ylin1(:,1) =R(:,j)*imp;    for t=2:H, Ylin1(:,t) =T*Ylin1(:,t-1);  end
    Ylin10 = zeros(n,H); Ylin10(:,1)=R(:,j)*10*imp; for t=2:H, Ylin10(:,t)=T*Ylin10(:,t-1); end
    G1 = Ynl1 - Ylin1; G10 = Ynl10 - Ylin10;
    [~, iv] = max(max(abs(G1),[],2));
    pk = @(z) z(find(abs(z)==max(abs(z)),1));
    g1pk = pk(G1(iv,:)); g10pk = pk(G10(iv,:)); mg10 = max(abs(G10(:)));
    ratio = NaN; if abs(g1pk)>0, ratio = g10pk/g1pk; end
    newt = max(mr1,mr10); maxnewt = max(maxnewt,newt);
    if mg10 < NOISE
        verd = 'OK(negl)';
    elseif ~isnan(ratio) && ratio>=80 && ratio<=120
        verd = 'OK(quad)';
    else
        verd = 'CHECK'; fo_ok = false;
    end
    if newt >= 1e-10, newt_ok = false; end
    rows{end+1} = sprintf('%-14s %12.3e %-12s %9.1f %9.1e %s', SUB{s}, max(abs(G1(:))), ['(' M_.endo_names{iv} ')'], ratio, newt, verd);
end

gate_ok = ok && backward_ok && ss_ok && nlrows_ok && fo_ok && newt_ok;
gs = 'FAIL'; if gate_ok, gs='PASS'; end

L = {};
L{end+1} = '========== au_pac NONLINEAR-PATH gate (REGIME=0) ==========';
L{end+1} = sprintf('ran=%d  backward(max|Jp1|<1e-10)=%d', ok, backward_ok);
L{end+1} = sprintf('max|static resid @ dr.ys| = %.3e  [< 1e-6; assert_ss_resid, C5]  ss_ok=%d', ss_maxres, ss_ok);
mt = 'MISMATCH'; if nlrows_ok, mt = 'MATCH'; end
L{end+1} = sprintf('nonlinear Jacobian rows = %d  [%s]   [expect %d: %s]', numel(nlrows), nlnames, EXPECT_NLROWS, mt);
L{end+1} = sprintf('max Newton residual (subset) = %.1e   [< 1e-10 => %d]', maxnewt, newt_ok);
L{end+1} = sprintf('first-order agreement (all subset shocks OK) = %d', fo_ok);
L{end+1} = '';
L = [L, rows];
L{end+1} = '';
L{end+1} = sprintf('NL GATE: ran=%d backward=%d ss=%d nlmatch=%d newt=%d firstorder=%d  => %s', ok, backward_ok, ss_ok, nlrows_ok, newt_ok, fo_ok, gs);
L{end+1} = '===========================================================';
txt = strjoin(L,'\n'); fprintf('\n%s\n', txt);
fid=fopen('gates/check_nl_report.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);

assert(gate_ok, 'check_nl GATE FAILED: ran=%d backward=%d ss=%d nlrows=%d(expect %d) newt=%d firstorder=%d', ...
       ok, backward_ok, ss_ok, nlrows_ok, EXPECT_NLROWS, newt_ok, fo_ok);
fprintf('check_nl GATE PASSED.\n');

% ===================== local functions =====================
function [Y, maxres] = backsolve(n,ne,ys,params,rv,cv,cp,j,imp,H,T,R)
    Y = repmat(ys,1,H); maxres = 0;
    for t=1:H
        x = zeros(1,ne); if t==1, x(j)=imp; end
        if t==1, ylag = ys; else, ylag = Y(:,t-1); end
        yt = ys + T*(ylag-ys); if t==1, yt = yt + R(:,j)*imp; end
        rfin = Inf;
        for it=1:12
            r = au_pac.dynamic_resid([ylag; yt; ys], x, params, ys);
            rfin = max(abs(r));
            if rfin < 1e-12, break; end
            g1 = full(au_pac.dynamic_g1([ylag; yt; ys], x, params, ys, rv,cv,cp));
            yt = yt - g1(:,n+1:2*n) \ r;
        end
        maxres = max(maxres, rfin); Y(:,t) = yt;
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
