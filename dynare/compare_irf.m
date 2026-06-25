% compare_irf.m -- 1-std IRF peaks for a grid of shocks x variables, for the config in DYN_FLAGS.
% Run once with VAR flags and once with O2 flags; compare the printed tables to see whether the
% O2 hybrid (MCE on permanent-income pv_yh + unemployment pv_u_gap) differs from the VAR on
% NON-monetary shocks (where forward-looking consumption/labour expectations bite).
%
% Handles both solution paths: forward (O2) -> oo_.irfs; backward (VAR REGIME=0) -> manual T/R.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS'); if isempty(flags), flags = '-DREGIME=0'; end
eval(['dynare au_pac.mod ' flags ' nograph']);

n = M_.endo_nbr; ne = M_.exo_nbr;
SHOCKS = {'eps_i','eps_g','eps_q','eps_c','eps_wtH','eps_lambdaN_LR','eps_wdr'};
VARS   = {'yhat_au','dln_c','dln_n','s_gap','pi_au'};
H = 200;

use_irfs = isfield(oo_,'irfs') && ~isempty(fieldnames(oo_.irfs));
% GUARD (2026-06-22): T=-(J0\Jm1) DROPS the lead block (g1 cols 2n+1:3n) -> exact ONLY for a backward
% model (maximum_lead==0). For a forward regime whose decision rule failed to solve (oo_.irfs empty /
% ghx empty|NaN) this fallback silently zeroes the forward jumpers and emits a MYOPIC IRF posing as
% model-consistent (the regime_irf_MCE.csv bug). Refuse it -- run check_bk.m to diagnose BK/SS.
if M_.maximum_lead > 0 && ~use_irfs
    has_ghx = isfield(oo_,'dr') && isfield(oo_.dr,'ghx') && ~isempty(oo_.dr.ghx) && all(isfinite(oo_.dr.ghx(:)));
    error('%s: forward regime (maximum_lead=%d) has NO valid forward solution (oo_.irfs empty, ghx finite=%d). Refusing the lead-dropping backward T/R fallback. Run check_bk.m to diagnose BK/SS.', mfilename, M_.maximum_lead, has_ghx);
end
if ~use_irfs
    % backward REGIME=0: build transition at ss=0 and propagate
    ss = zeros(n,1);
    g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
    T = -(J0\Jm1); R = -(J0\Jexo);
end
stdv = sqrt(diag(M_.Sigma_e));
vidx = @(v) find(strcmp(M_.endo_names,v),1);
sidx = @(s) find(strcmp(M_.exo_names,s),1);

fprintf('\n############ 1-std IRF peaks | config: %s ############\n', flags);
fprintf('%-10s', 'shock\\var'); for k=1:numel(VARS), fprintf('%14s', VARS{k}); end; fprintf('\n');
for si=1:numel(SHOCKS)
    sh = SHOCKS{si}; j = sidx(sh);
    if isempty(j), fprintf('%-10s  (shock not in model)\n', sh); continue; end
    if ~use_irfs
        Y = zeros(n,H); Y(:,1)=R(:,j)*stdv(j); for t=2:H, Y(:,t)=T*Y(:,t-1); end
    end
    fprintf('%-10s', sh);
    for vi=1:numel(VARS)
        v = VARS{vi};
        if use_irfs
            fn = [v '_' sh];
            if isfield(oo_.irfs,fn), series = oo_.irfs.(fn); else, series = []; end
        else
            ii = vidx(v); if isempty(ii), series=[]; else, series = Y(ii,:); end
        end
        if isempty(series), fprintf('%14s','--');
        else, [~,q]=max(abs(series)); fprintf('%+11.4f@%2d', series(q)*100, q); end
    end
    fprintf('\n');
end
fprintf('  (values = %% peak for a 1-std shock; @Q = quarter of peak)\n');
fprintf('####################################################################\n');
