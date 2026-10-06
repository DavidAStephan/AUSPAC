% solve_backward_nl.m -- NONLINEAR backward-recursive (perfect-foresight) solve of the
% PRODUCTION REGIME=0 AUSPAC. This is the reference-aligned route flagged in the nominal-PxQ
% migration (NEXT_PROJECT_nominal_PQ_migration_2026-06-17.md, Phase-2 fork option (b)):
%   - FR-BDF is "a non-linear model" solved under perfect foresight (wp736 p.117);
%   - ECB-MC simulates with "Dynare solution routines for backward-looking models" (WP3119 p.14).
% AUSPAC REGIME=0 is PURELY BACKWARD, so the exact nonlinear deterministic solve is a simple
% period-by-period Newton on the GENERATED dynamic_resid (which Dynare already STATIONARIZED, so
% the log_trend_var/log_deflator machinery is handled symbolically -- no deterministic-solver
% trend incompatibility). Evaluating the EXACT equations each period ACTIVATES the committed
% Divisia piQ reweighting term `(1/100)*Sum share_Qi_nom(-1)*Dp_Qi_level`, a product of two
% SS-zero deviations and therefore IDENTICALLY ZERO at stoch_simul(order=1).
%
% OUTPUT: for each shock, the LINEAR (order=1, T/R) IRF vs the NONLINEAR IRF, and their gap.
% The gap = the live endogenous-share reweighting. We also run 1x and 10x impulses: a genuine
% second-order term scales QUADRATICALLY, so the 10x gap should be ~100x the 1x gap (the
% signature that this is the real reweighting, not numerical noise).
%
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "solve_backward_nl"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n  = M_.endo_nbr; ne = M_.exo_nbr;
ys = oo_.dr.ys;                      % the true deviation+level steady state (fixed point)
params = M_.params;
rv = M_.dynamic_g1_sparse_rowval; cv = M_.dynamic_g1_sparse_colval; cp = M_.dynamic_g1_sparse_colptr;
vidx = @(v) find(strcmp(M_.endo_names,v),1);
sidx = @(s) find(strcmp(M_.exo_names,s),1);

% --- sanity: SS is a fixed point + model is purely backward (lead-block Jacobian ~ 0) ---
r_ss = au_pac.dynamic_resid([ys;ys;ys], zeros(1,ne), params, ys);
g1ss = full(au_pac.dynamic_g1([ys;ys;ys], zeros(1,ne), params, ys, rv,cv,cp));
Jm1 = g1ss(:,1:n); J0ss = g1ss(:,n+1:2*n); Jp1 = g1ss(:,2*n+1:3*n); Jexo = g1ss(:,3*n+1:3*n+ne);
fprintf('\n[setup] max|resid@SS| = %.3e   max|lead-block Jac| (backward check, want ~0) = %.3e\n', ...
        max(abs(r_ss)), max(abs(Jp1(:))));

% --- LINEAR (order=1) transition = exactly the production stoch_simul(order=1) decision rule ---
T = -(J0ss\Jm1); R = -(J0ss\Jexo);

% --- LINEARITY AUDIT: prove the ONLY model nonlinearity is the piQ reweighting term. If true,
% the order=1 linear path EQUALS the full model with the reweighting KNOCKED OUT (the rest is
% exactly linear), so gap = nl - lin is EXACTLY the live endogenous-share reweighting effect. ---
yp = ys;
pnames = {'share_Qm_nom','share_Qnm_nom','share_Qnmk_nom','share_Qdw_nom', ...
          'pQ_level_nm','p_Qm_level','p_Qg_level','p_Qdw_level'};
for k=1:numel(pnames), yp(vidx(pnames{k})) = yp(vidx(pnames{k})) + 0.5; end
g1p = full(au_pac.dynamic_g1([yp;yp;yp], zeros(1,ne), params, ys, rv,cv,cp));
dJ  = abs(g1p - g1ss);
difrows = find(any(dJ > 1e-9, 2)); difcols = find(any(dJ > 1e-9, 1));
fprintf('\n[linearity audit] # dynamic-Jacobian ROWS that change under perturbation = %d (want 1 = the piQ eq)\n', numel(difrows));
blk = {'lag','con','led'};
fprintf('[linearity audit] differing columns: ');
for c=difcols, fprintf('%s[%s] ', M_.endo_names{mod(c-1,n)+1}, blk{ceil(c/n)}); end; fprintf('\n');

H = 120;
SHOCKS   = {'eps_tot_perm','eps_pcom','eps_i'};
IMPULSE  = [10.0,          3.0,       0.25];      % perm ToT ~10%; commodity cycle; monetary 100bp
REPVARS  = {'piQ','pi_au','pi_c','yhat_au','pQ_level','pQ_level_nm','p_Qm_level', ...
            'share_Qm_nom','share_Qnm_nom','share_x_nom','i_au','dln_c'};

L = {}; L{end+1} = sprintf('===== NONLINEAR backward solve vs order=1 linear (REGIME=0) | H=%d =====', H);
for si = 1:numel(SHOCKS)
    sh = SHOCKS{si}; j = sidx(sh);
    if isempty(j), L{end+1}=sprintf('-- %s not in model --',sh); continue; end
    imp = IMPULSE(si);

    % linear (order=1) IRF for the SAME impulse (1x and 10x)
    Ylin   = zeros(n,H); Ylin(:,1)  =R(:,j)*imp;    for t=2:H, Ylin(:,t)  =T*Ylin(:,t-1);   end
    Ylin10 = zeros(n,H); Ylin10(:,1)=R(:,j)*10*imp; for t=2:H, Ylin10(:,t)=T*Ylin10(:,t-1); end

    % nonlinear IRF (1x and 10x to test quadratic scaling of the correction)
    Y1  = backsolve(n,ne,ys,params,rv,cv,cp,j,imp,    H,T,R) - ys;
    Y10 = backsolve(n,ne,ys,params,rv,cv,cp,j,10*imp, H,T,R) - ys;

    L{end+1} = sprintf('\n#### shock %s (impulse=%.3g) ####', sh, imp);
    L{end+1} = sprintf('%-15s %12s %12s %12s %12s', 'var','lin peak','nl peak','gap(nl-lin)','gap10/gap1');
    for vi=1:numel(REPVARS)
        v = REPVARS{vi}; ii = vidx(v); if isempty(ii), continue; end
        lin = Ylin(ii,:); nl = Y1(ii,:); gap1 = nl - lin; gap10 = Y10(ii,:) - Ylin10(ii,:);
        pk = @(z) z(find(abs(z)==max(abs(z)),1));
        g1pk = pk(gap1); g10pk = pk(gap10);
        ratio = NaN; if abs(g1pk)>1e-14, ratio = g10pk/g1pk; end
        L{end+1} = sprintf('%-15s %12.5f %12.5f %12.3e %12.2f', v, pk(lin), pk(nl), g1pk, ratio);
    end
end
L{end+1} = sprintf('\n[interpretation] gap(nl-lin) = the live endogenous-share reweighting (Divisia piQ),');
L{end+1} = sprintf('  identically 0 at order=1. gap10/gap1 ~ 100 confirms it is genuinely 2nd-order (quadratic).');
txt = strjoin(L,'\n'); fprintf('\n%s\n', txt);
fid=fopen('solve_backward_nl_report.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);

% ===== local function: exact nonlinear backward recursion (Newton per period) =====
function Y = backsolve(n,ne,ys,params,rv,cv,cp,j,imp,H,T,R)
    Y = repmat(ys,1,H);                       % path; baseline (x=0) stays at ys
    for t=1:H
        x = zeros(1,ne); if t==1, x(j)=imp; end
        if t==1, ylag = ys; else, ylag = Y(:,t-1); end
        yt = ys + T*(ylag-ys);                % warm start = linear prediction
        if t==1, yt = yt + R(:,j)*imp; end
        for it=1:10
            r  = au_pac.dynamic_resid([ylag; yt; ys], x, params, ys);
            if max(abs(r)) < 1e-12, break; end
            g1 = full(au_pac.dynamic_g1([ylag; yt; ys], x, params, ys, rv,cv,cp));
            yt = yt - g1(:,n+1:2*n) \ r;
        end
        Y(:,t) = yt;
    end
end
