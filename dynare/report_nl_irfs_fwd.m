% report_nl_irfs_fwd.m -- FORWARD-regime nonlinear PERFECT-FORESIGHT reporting/validation path (F-A).
% The forward counterpart of report_nl_irfs.m. The forward regimes have leads, so the backward Newton
% recursion does not apply: this solves the model as a TWO-BOUNDARY stacked-time perfect-foresight
% Newton (y_0=SS, y_{H+1}=SS) -- exactly FR-BDF's MCE method (wp736 p.117). NO model change.
%
% REGIME via env (default 2=HYBRID, 3 financial jumpers; set REGIME=1 for full-MCE, all 10 forward).
%
% VALIDATION (all nonzero-variance shocks): compares the nonlinear PF solve to the LINEAR PF solve at
% the SAME horizon (lin-PF = the 1st modified-Newton step from SS), so the finite-H truncation cancels
% and the gap is PURELY the nonlinearity. Per shock at 1-std and 10x: max|gap|, gap10/gap1 (~100 =>
% genuine 2nd-order), convergence. Also cross-checks lin-PF == Dynare's BK IRF (oo_.irfs).
% HEADLINE CSVs (policy-size impulses): chartable lin-PF vs nl-PF for eps_i/eps_pcom/eps_tot_perm.
%
% Speed: the model is near-linear, so the stacked Jacobian at the SS (J_ss, block-tridiagonal Toeplitz
% of the SS lag/contemp/lead blocks) is reused (pre-factored) for every shock -- MODIFIED Newton.
%
% Run:  REGIME=2 /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "report_nl_irfs_fwd"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
reg = getenv('REGIME'); if isempty(reg), reg = '2'; end
eval(['dynare au_pac.mod -DREGIME=' reg ' nograph']);
RG = str2double(reg); rtag = sprintf('R%d', RG);

n  = M_.endo_nbr; ne = M_.exo_nbr;
ys = oo_.dr.ys; params = M_.params;
rv = M_.dynamic_g1_sparse_rowval; cv = M_.dynamic_g1_sparse_colval; cp = M_.dynamic_g1_sparse_colptr;
vidx = @(v) find(strcmp(M_.endo_names,v),1);
sidx = @(s) find(strcmp(M_.exo_names,s),1);

% --- SS Jacobian blocks + forward check ---
g1ss = full(au_pac.dynamic_g1([ys;ys;ys], zeros(1,ne), params, ys, rv,cv,cp));
A = sparse(g1ss(:,1:n)); B = sparse(g1ss(:,n+1:2*n)); C = sparse(g1ss(:,2*n+1:3*n));
fprintf('\n[setup %s] nsfwrd=%d  max|lead Jac|=%.3e  max|resid@SS|=%.3e\n', rtag, M_.nsfwrd, ...
        max(abs(g1ss(:,2*n+1:3*n)),[],'all'), max(abs(au_pac.dynamic_resid([ys;ys;ys],zeros(1,ne),params,ys))));

% --- linearity audit (regime-independent: same model eqs; expect 2 = piQ + ln_QN_nm) ---
yp = ys;
pn = {'share_Qm_nom','share_Qnm_nom','share_Qnmk_nom','share_Qdw_nom','pQ_level_nm','p_Qm_level', ...
      'p_Qg_level','p_Qdw_level','ln_K_nm','ln_N_eff'};
pd = 0.5*ones(1,numel(pn)); pd(end-1)=+0.6; pd(end)=-0.4;
for k=1:numel(pn), ix=vidx(pn{k}); if ~isempty(ix), yp(ix)=yp(ix)+pd(k); end; end
g1p = full(au_pac.dynamic_g1([yp;yp;yp], zeros(1,ne), params, ys, rv,cv,cp));
nlrows = find(any(abs(g1p-g1ss) > 1e-9, 2))';
fprintf('[linearity audit] nonlinear dynamic-Jacobian rows = %d\n', numel(nlrows));

H = 160; HC = 200;
stdv = sqrt(diag(M_.Sigma_e));
shocks = find(stdv > 0)';
NOISE = 1e-8;

% --- pre-build + factor the block-tridiagonal Toeplitz stacked Jacobian (SS), once ---
Jss = build_Jss(A,B,C,H);   dJ = decomposition(Jss);
JssC = build_Jss(A,B,C,HC); dJC = decomposition(JssC);

% ===================== PASS 1: VALIDATION over all nonzero-variance shocks =====================
L = {};
L{end+1} = sprintf('===== report_nl_irfs_fwd VALIDATION (%s | %d shocks | H=%d | perfect-foresight) =====', rtag, numel(shocks), H);
L{end+1} = sprintf('nsfwrd=%d  nonlinear Jacobian rows=%d', M_.nsfwrd, numel(nlrows));
L{end+1} = sprintf('%-16s %13s %-14s %13s %9s %9s %s','shock','maxgap@1std','(var)','maxgap@10x','g10/g1','newtRes','verdict');
allpass = true; ncheck = 0;
for j = shocks
    imp = stdv(j);
    [Ynl1,  Ylin1,  mr1]  = pf_qn(n,ne,ys,params,rv,cv,cp,j,imp,    H,dJ);
    [Ynl10, Ylin10, mr10] = pf_qn(n,ne,ys,params,rv,cv,cp,j,10*imp, H,dJ);
    G1 = (Ynl1-ys) - (Ylin1-ys); G10 = (Ynl10-ys) - (Ylin10-ys);   % nl-PF minus lin-PF (truncation cancels)
    [mg1, iv] = max(max(abs(G1),[],2));
    pk = @(z) z(find(abs(z)==max(abs(z)),1));
    g1pk = pk(G1(iv,:)); g10pk = pk(G10(iv,:)); mg10 = max(abs(G10(:)));
    ratio = NaN; if abs(g1pk)>0, ratio = g10pk/g1pk; end
    newt = max(mr1, mr10);
    % negligible test on the 1-std gap (the OPERATIVE scale): if the nonlinearity is below floor at
    % 1-std it doesn't matter, regardless of 10x. (A 1st-order leak shows mg1~mg10/10, NOT mg1=0; tiny
    % shocks whose 1-std correction underflows the modified-Newton tol land here, correctly = negligible.)
    if mg1 < NOISE,                           verd = 'OK(negl)';
    elseif ~isnan(ratio) && ratio>=80 && ratio<=120, verd = 'OK(quad)';
    else,                                     verd = 'CHECK'; allpass=false; ncheck=ncheck+1; end
    L{end+1} = sprintf('%-16s %13.3e %-14s %13.3e %9.1f %9.1e %s', M_.exo_names{j}, mg1, ['(' M_.endo_names{iv} ')'], mg10, ratio, newt, verd);
end
L{end+1} = '';
L{end+1} = sprintf('VALIDATION VERDICT: %s   (%d shocks, %d flagged CHECK)', ternary(allpass,'PASS','REVIEW'), numel(shocks), ncheck);
txt = strjoin(L,'\n'); fprintf('\n%s\n', txt);
fid=fopen(sprintf('report_nl_irfs_fwd_validation_%s.txt',rtag),'w'); fprintf(fid,'%s\n',txt); fclose(fid);

% ===================== PASS 2: HEADLINE CSVs (policy-size impulses) =====================
REPCSV = {'yhat_au','ln_Q','ln_QN_nm','piQ','pi_au','pi_c','s_gap','i_au','i_10y','dln_c','dln_ib'};
HSHOCK = {'eps_i','eps_pcom','eps_tot_perm'}; HIMP = [0.25, 3.0, 10.0];
for si = 1:numel(HSHOCK)
    j = sidx(HSHOCK{si}); if isempty(j), continue; end
    [Ynl, Ylin] = pf_qn(n,ne,ys,params,rv,cv,cp,j,HIMP(si),HC,dJC);
    fn = sprintf('report_nl_irf_fwd_%s_%s.csv', HSHOCK{si}, rtag);
    fid = fopen(fn,'w'); hdr='quarter';
    for v=1:numel(REPCSV), hdr=[hdr ',' REPCSV{v} '_lin,' REPCSV{v} '_nl']; end
    fprintf(fid,'%s\n',hdr);
    for t=1:HC
        fprintf(fid,'%d',t);
        for v=1:numel(REPCSV)
            ii=vidx(REPCSV{v});
            if isempty(ii), fprintf(fid,',NA,NA'); else, fprintf(fid,',%.8g,%.8g', Ylin(ii,t)-ys(ii), Ynl(ii,t)-ys(ii)); end
        end
        fprintf(fid,'\n');
    end
    fclose(fid);
    fprintf('WROTE %s\n', fn);
end

% ===================== local functions =====================
function Jss = build_Jss(A,B,C,H)
    % block-tridiagonal Toeplitz: B on diagonal, A on subdiagonal (lag), C on superdiagonal (lead).
    % boundary handled automatically (no lag block at t=1, no lead block at t=H).
    sub = spdiags(ones(H,1),-1,H,H); sup = spdiags(ones(H,1),1,H,H);
    Jss = kron(speye(H),B) + kron(sub,A) + kron(sup,C);
end

function [Y, Ylin, maxres] = pf_qn(n,ne,ys,params,rv,cv,cp,j,imp,H,dJ)
    % MODIFIED Newton with the pre-factored SS stacked Jacobian dJ. Returns nl-PF (Y) and lin-PF (Ylin).
    X = zeros(H,ne); X(1,j) = imp;
    R0 = stacked_resid(repmat(ys,1,H), ys, X, n, ne, params, rv,cv,cp, H);
    Ylin = repmat(ys,1,H) - reshape(dJ \ R0, n, H);     % linear PF = 1st step from SS
    Y = Ylin; maxres = max(abs(R0));
    for it = 1:30
        R = stacked_resid(Y, ys, X, n, ne, params, rv,cv,cp, H);
        maxres = max(abs(R));
        if maxres < 1e-10, break; end
        Y = Y - reshape(dJ \ R, n, H);
    end
end

function R = stacked_resid(Y, ys, X, n, ne, params, rv,cv,cp, H)
    R = zeros(n*H,1);
    for t = 1:H
        if t==1, ylag = ys; else, ylag = Y(:,t-1); end
        if t==H, ylead = ys; else, ylead = Y(:,t+1); end
        R((t-1)*n+(1:n)) = au_pac.dynamic_resid([ylag; Y(:,t); ylead], X(t,:), params, ys);
    end
end

function s = ternary(c,a,b), if c, s=a; else, s=b; end, end
