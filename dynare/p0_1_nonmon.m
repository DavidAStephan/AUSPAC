% p0_1_nonmon.m -- ECB-(RE)BASE MCE-fix workplan P0.1: the PIVOTAL non-monetary re-baseline.
% Decides PATH A (cure holds, stay on main) vs PATH B (re-base to ll) by re-measuring the
% non-monetary IRFs on current HEAD. Config via env DYN_FLAGS (default -DREGIME=0).
% Handles backward (REGIME=0 -> manual T/R) and forward (O2 -> oo_.irfs), like compare_irf.m.
%
% DOCUMENTED BLOWN-UP reference (project_var_dl_nonmonetary_blowup, pre-cure 2026-06-08):
%   eps_g  1%GDP:  ln_Q +116.9%, yhat_au +72.9%  (1-std yhat_au +21.86)
%   eps_pcom 10%:  ln_Q +20.8%,  s_gap  -285%
%   eps_q_us 1pp:  s_gap -15.8%
% DECISION RULE: if these reproduce (~tens-to-hundreds of %), PATH B. If single-digit %, PATH A (cured).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS'); if isempty(flags), flags = '-DREGIME=0'; end
eval(['dynare au_pac.mod ' flags ' nograph']);

n = M_.endo_nbr; ne = M_.exo_nbr;
stdv = sqrt(diag(M_.Sigma_e));
vidx = @(v) find(strcmp(M_.endo_names,v),1);
sidx = @(s) find(strcmp(M_.exo_names,s),1);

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
    ss = zeros(n,1);
    g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
    T = -(J0\Jm1); R = -(J0\Jexo);
    fprintf('\n[backward] max|eig(T)| = %.5f\n', max(abs(eig(T))));
else
    fprintf('\n[forward] using oo_.irfs (per 1-std)\n');
end
H = 200;

% shock -> reference size for scaling (eps_i->100bp uses 0.25 quarterly convention)
% FIX 2026-06-22: eps_g/eps_q_us/eps_wdr are FRACTION-class (stderr ~0.003-0.011, "-> fraction"),
% so 1pp = 0.01, NOT 1.0. The old REF=1.0 silently scaled them to 100pp shocks -> the bogus
% "+17% s_gap / +50% ln_Q / +196% pi_au" headline numbers. Now matches check_bk_var.m's NONMON
% convention (eps_g/eps_q_us/eps_wdr = 0.01; eps_pcom = 10.0 percent-class; eps_i = 0.25 = 100bp).
SH = {'eps_i','eps_g','eps_pcom','eps_q_us','eps_wdr'};
REF= [ 0.25,   0.01,   10.0,      0.01,      0.01 ];
LBL= {'100bp','1%GDP','10%',      '1pp',     '1pp'};
% {var, display scale} per the two-class units doctrine (classify_scale.m): FRACTION-class
% quantities x100, PERCENT-class nominals (inflation/rates) x1. FIX 2026-06-22: pi_au is
% PERCENT-class -> x1, NOT x100 (the old blanket *100 reported -0.29pp CPI as "-29%").
VARS = {'yhat_au',100; 'ln_Q',100; 's_gap',100; 'dln_c',100; 'pi_au',1};

fprintf('\n############ P0.1 non-monetary re-baseline | config: %s ############\n', flags);
fprintf('%-9s %-7s', 'shock','scale');
for k=1:size(VARS,1), fprintf('%18s', VARS{k,1}); end; fprintf('\n');
for si=1:numel(SH)
    sh = SH{si}; j = sidx(sh);
    if isempty(j), fprintf('%-9s  (not in model)\n', sh); continue; end
    if use_irfs
        getser = @(v) (isfield(oo_.irfs,[v '_' sh]) * 1) ;
    else
        Y = zeros(n,H); Y(:,1)=R(:,j)*stdv(j); for t=2:H, Y(:,t)=T*Y(:,t-1); end
    end
    sc = REF(si)/stdv(j);                          % 1-std series -> reference-size shock
    fprintf('%-9s %-7s', sh, LBL{si});
    for vi=1:size(VARS,1)
        v = VARS{vi,1}; dispsc = VARS{vi,2};   % dispsc = 100 (fraction-class) or 1 (percent-class)
        if use_irfs
            fn=[v '_' sh];
            if isfield(oo_.irfs,fn), series=oo_.irfs.(fn); else, series=[]; end
        else
            ii=vidx(v); if isempty(ii), series=[]; else, series=Y(ii,:); end
        end
        if isempty(series), fprintf('%18s','--');
        else
            [~,q]=max(abs(series)); pk=series(q);
            fprintf('  %+8.2f%%@%-3d', pk*sc*dispsc, q);   % SCALED-to-reference peak, % (class-correct units)
        end
    end
    fprintf('\n');
end
fprintf('  (values = SCALED-to-reference %% peak @Q; eps_i=100bp, eps_g=1%%GDP, eps_pcom=10%%, foreign=1pp)\n');
fprintf('  VERDICT: tens-to-hundreds %% on eps_g/eps_pcom => BLOW-UP (PATH B); single-digit %% => CURED (PATH A)\n');
fprintf('#################################################################################\n');
