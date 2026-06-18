% report_nl_irfs.m -- NONLINEAR backward-recursive (perfect-foresight) IRF REPORTING PATH
% for the PRODUCTION REGIME=0 AUSPAC.  P-A of the nonlinear-solve promotion
% (NEXT_SESSION_genuine_nonlinear_CES_2026-06-18.md §9.8).  GENERALIZES solve_backward_nl.m
% from a 3-shock diagnostic to the full shock set.  IT DOES NOT CHANGE THE MODEL.
%
% WHY: the whole REGIME=0 reporting stack (extract_regime_irfs / check_moments / check_bk_var)
% is the LINEAR T/R map, so the genuine model nonlinearities -- the Divisia piQ reweighting
% today, the FR-BDF CES aggregator once written (P-C) -- are structurally INVISIBLE.  FR-BDF is
% solved as a NONLINEAR model (wp736 p.117; VAR-based = nonlinear backward recursion).  AUSPAC
% REGIME=0 is PURELY BACKWARD (maximum_lead=0), so the exact nonlinear deterministic solve is a
% period-by-period Newton on the GENERATED dynamic_resid (Dynare already STATIONARIZED it, so the
% log_trend_var/log_deflator machinery is symbolic -- no det-solver trend clash).
%
% TWO PASSES:
%  (1) VALIDATION (all nonzero-variance shocks): prove the nonlinear path == the order-1 path to
%      FIRST order, with any divergence being genuinely 2nd-order.  Per shock at 1-std and 10x:
%      max|gap(nl-lin)|, and gap10/gap1 (a true 2nd-order term scales ~100x; a FIRST-order
%      discrepancy would scale ~10x => 'CHECK' => a bug or an unknown first-order nonlinearity).
%      Also: the LINEARITY AUDIT (# of state-dependent / nonlinear dynamic-Jacobian rows) and the
%      per-period Newton convergence residual.
%  (2) HEADLINE CSVs (policy-size impulses): chartable nonlinear IRFs (lin & nl side by side) for
%      eps_i (100bp), eps_pcom, eps_tot_perm -- mirrors extract_regime_irfs.m so the nl path can be
%      charted exactly like the order-1 path.  Once the CES is written (P-C) the CES wedge shows
%      here as a real reported number on real-side shocks.
%
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "report_nl_irfs"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n  = M_.endo_nbr; ne = M_.exo_nbr;
ys = oo_.dr.ys; params = M_.params;
rv = M_.dynamic_g1_sparse_rowval; cv = M_.dynamic_g1_sparse_colval; cp = M_.dynamic_g1_sparse_colptr;
vidx = @(v) find(strcmp(M_.endo_names,v),1);
sidx = @(s) find(strcmp(M_.exo_names,s),1);

% --- backward check + the order-1 linear transition (== production stoch_simul(order=1) rule) ---
r_ss = au_pac.dynamic_resid([ys;ys;ys], zeros(1,ne), params, ys);
g1ss = full(au_pac.dynamic_g1([ys;ys;ys], zeros(1,ne), params, ys, rv,cv,cp));
Jm1 = g1ss(:,1:n); J0ss = g1ss(:,n+1:2*n); Jp1 = g1ss(:,2*n+1:3*n); Jexo = g1ss(:,3*n+1:3*n+ne);
fprintf('\n[setup] max|resid@SS|=%.3e   max|lead-block Jac| (backward check, want ~0)=%.3e\n', ...
        max(abs(r_ss)), max(abs(Jp1(:))));
T = -(J0ss\Jm1); R = -(J0ss\Jexo);

% --- LINEARITY AUDIT: count the dynamic-Jacobian rows (equations) that are state-dependent.
% Perturb price/share LEVELS; rows whose Jacobian entries move = the genuine model nonlinearities.
% Today this is 1 (the Divisia piQ reweighting); after the CES rewrite (P-C) it should become 2. ---
yp = ys;
pn = {'share_Qm_nom','share_Qnm_nom','share_Qnmk_nom','share_Qdw_nom','pQ_level_nm','p_Qm_level', ...
      'p_Qg_level','p_Qdw_level','ln_K_nm','ln_N_eff'};
% ASYMMETRIC deltas: the CES depends on the DIFFERENCE (ln_K_nm - ln_N_eff); a UNIFORM +0.5 on both
% leaves that difference (hence the CES Jacobian row for ln_QN_nm) UNCHANGED and the nonlinearity goes
% UNDETECTED. Perturb ln_K_nm/ln_N_eff in OPPOSITE directions so z=K-N moves; shares/prices keep +0.5 (piQ row).
pd = 0.5*ones(1,numel(pn)); pd(end-1)=+0.6; pd(end)=-0.4;   % last two entries = ln_K_nm, ln_N_eff
for k=1:numel(pn), ix=vidx(pn{k}); if ~isempty(ix), yp(ix)=yp(ix)+pd(k); end; end
g1p = full(au_pac.dynamic_g1([yp;yp;yp], zeros(1,ne), params, ys, rv,cv,cp));
nlrows = find(any(abs(g1p-g1ss) > 1e-9, 2))';
fprintf('[linearity audit] # nonlinear dynamic-Jacobian rows = %d\n', numel(nlrows));
for rr = nlrows, fprintf('   nonlinear equation row %d: %s\n', rr, eqname(M_, rr)); end

H = 160;                          % validation horizon (gaps peak early; cheaper than 200)
HC = 200;                         % headline-CSV horizon (matches production irf=200)
stdv = sqrt(diag(M_.Sigma_e));
shocks = find(stdv > 0)';         % nonzero-variance structural shocks only
NOISE = 1e-8;                     % gaps below this = numerical (Newton tol 1e-12 over H periods)

% ===================== PASS 1: VALIDATION over ALL nonzero-variance shocks =====================
L = {};
L{end+1} = sprintf('===== report_nl_irfs VALIDATION (REGIME=0 | %d nonzero-var shocks | H=%d) =====', numel(shocks), H);
L{end+1} = sprintf('nonlinear dynamic-Jacobian rows: %d   [%s]', numel(nlrows), strjoin(arrayfun(@(r) eqname(M_,r), nlrows, 'uni',0), ', '));
L{end+1} = sprintf('%-16s %13s %-14s %13s %9s %9s %s', 'shock','maxgap@1std','(var)','maxgap@10x','g10/g1','newtRes','verdict');
allpass = true; ncheck = 0;
for j = shocks
    imp = stdv(j);
    [Ynl1,  mr1]  = backsolve(n,ne,ys,params,rv,cv,cp,j,imp,    H,T,R); Ynl1  = Ynl1  - ys;
    [Ynl10, mr10] = backsolve(n,ne,ys,params,rv,cv,cp,j,10*imp, H,T,R); Ynl10 = Ynl10 - ys;
    Ylin1  = zeros(n,H); Ylin1(:,1) =R(:,j)*imp;     for t=2:H, Ylin1(:,t) =T*Ylin1(:,t-1);  end
    Ylin10 = zeros(n,H); Ylin10(:,1)=R(:,j)*10*imp;  for t=2:H, Ylin10(:,t)=T*Ylin10(:,t-1); end
    G1 = Ynl1 - Ylin1; G10 = Ynl10 - Ylin10;
    [mg1, iv] = max(max(abs(G1),[],2));            % the var carrying the largest gap@1std
    pk  = @(z) z(find(abs(z)==max(abs(z)),1));
    g1pk = pk(G1(iv,:)); g10pk = pk(G10(iv,:));
    mg10 = max(abs(G10(:)));
    ratio = NaN; if abs(g1pk) > 0, ratio = g10pk/g1pk; end
    newt = max(mr1, mr10);
    if mg10 < NOISE
        verd = 'OK(negl)';
    elseif ~isnan(ratio) && ratio >= 80 && ratio <= 120
        verd = 'OK(quad)';
    else
        verd = 'CHECK'; allpass = false; ncheck = ncheck + 1;   % non-negligible AND not ~quadratic
    end
    L{end+1} = sprintf('%-16s %13.3e %-14s %13.3e %9.1f %9.1e %s', ...
                       M_.exo_names{j}, mg1, ['(' M_.endo_names{iv} ')'], mg10, ratio, newt, verd);
end
L{end+1} = '';
L{end+1} = sprintf('VALIDATION VERDICT: %s   (%d shocks, %d flagged CHECK)', ...
                   ternary(allpass,'PASS (nl == order-1 to 1st order; all divergence 2nd-order)','REVIEW'), numel(shocks), ncheck);
L{end+1} = '[note] OK(negl)=gap below 1e-8 numerical floor; OK(quad)=gap scales ~100x (genuine 2nd-order);';
L{end+1} = '       CHECK=non-negligible gap NOT scaling quadratically => a 1st-order discrepancy worth eyeballing.';
txt = strjoin(L,'\n'); fprintf('\n%s\n', txt);
fid=fopen('report_nl_irfs_validation.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);

% ===================== PASS 2: HEADLINE CSVs at policy-size impulses =====================
% Nonlinear IRFs are NOT scale-invariant -> shock at the ACTUAL policy size (not 1-std x sc).
REPCSV = {'ln_Q','yhat_au','yhat_nm','ln_QN_nm','ln_K_nm','ln_N_eff','piQ','pi_au','pi_c', ...
          'i_au','dln_c','dln_ib','share_Qm_nom','share_Qnm_nom'};
HSHOCK = {'eps_i','eps_pcom','eps_tot_perm'};
HIMP   = [0.25,    3.0,       10.0];          % 100bp ; commodity cycle ; perm ToT ~10%
for si = 1:numel(HSHOCK)
    j = sidx(HSHOCK{si}); if isempty(j), continue; end
    imp = HIMP(si);
    Ynl = backsolve(n,ne,ys,params,rv,cv,cp,j,imp,HC,T,R) - ys;
    Ylin = zeros(n,HC); Ylin(:,1)=R(:,j)*imp; for t=2:HC, Ylin(:,t)=T*Ylin(:,t-1); end
    fn = sprintf('report_nl_irf_%s.csv', HSHOCK{si});
    fid = fopen(fn,'w');
    hdr = 'quarter';
    for v=1:numel(REPCSV), hdr=[hdr ',' REPCSV{v} '_lin,' REPCSV{v} '_nl']; end
    fprintf(fid,'%s\n',hdr);
    for t=1:HC
        fprintf(fid,'%d',t);
        for v=1:numel(REPCSV)
            ii=vidx(REPCSV{v});
            if isempty(ii), fprintf(fid,',NA,NA'); else, fprintf(fid,',%.8g,%.8g', Ylin(ii,t), Ynl(ii,t)); end
        end
        fprintf(fid,'\n');
    end
    fclose(fid);
    fprintf('WROTE %s  (%s impulse=%.3g, H=%d; raw log-deviations, lin vs nl)\n', fn, HSHOCK{si}, imp, HC);
end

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
        maxres = max(maxres, rfin);
        Y(:,t) = yt;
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

function s = ternary(c,a,b), if c, s=a; else, s=b; end, end
