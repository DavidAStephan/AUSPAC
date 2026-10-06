% wedge_measure.m -- demand-vs-value-added wedge under simulation (scratch; repo READ-ONLY).
%
% Usage:
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd <v_ct_015 dir> -batch \
%     "addpath('<wedge dir>'); wedge_measure"
% -sd = the v_ct_015 saved-build dir so +au_pac is on the path (au_pac.dynamic_g1 callable)
% and its startup.m runs. NO recompile: M_/oo_ come from the saved
% au_pac/Output/au_pac_results.mat (REGIME=0 backward build, equation-identical to repo).
%
% Objects measured (all fraction-class, x100 = %):
%   sd_gap        = yhat_E - yhat_au   (statistical discrepancy; au_pac.mod:3430-3433)
%   yhat_E, yhat_au, yhat_nm_resid, ln_Q, ln_Q_E
% Shocks: eps_i 0.25 (100bp monetary), eps_lambdaN_LR 0.01 (permanent +1% TFP),
%         eps_g 0.01 (fiscal demand).
% T/R construction copied from a2close/run_variant.m (check_bk_var.m convention).

wdir = '/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/477db416-5e95-4227-a260-1e4ab371f049/scratchpad/wedge';
bdir = pwd;   % -sd puts us in v_ct_015
fprintf('[wedge] build dir = %s\n', bdir);

S = load(fullfile(bdir,'au_pac','Output','au_pac_results.mat'), 'M_', 'oo_');
M_ = S.M_; oo_ = S.oo_;
n  = M_.endo_nbr; ne = M_.exo_nbr;
ys = oo_.dr.ys;
fprintf('[wedge] loaded saved build: %d endo / %d exo / %d params\n', n, ne, M_.param_nbr);

% --- linearised backward transition (run_variant.m / check_bk_var.m convention) ---
yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1  = g1(:,        1 :   n);
J0   = g1(:,    n + 1 : 2*n);
Jp1  = g1(:,  2*n + 1 : 3*n);
Jexo = g1(:,  3*n + 1 : 3*n + ne);
backward = max(abs(Jp1(:))) < 1e-10;
assert(backward, 'wedge_measure: saved build is NOT purely backward (REGIME=0 expected).');
T = -(J0 \ Jm1);
R = -(J0 \ Jexo);
maxeig = max(abs(eig(T)));
fprintf('[wedge] backward=1  max|eig(T)|=%.9f\n', maxeig);

row = @(v) find(strcmp(M_.endo_names,v),1);
col = @(s) find(strcmp(M_.exo_names,s),1);

vars   = {'sd_gap','yhat_E','yhat_au','yhat_nm_resid','ln_Q','ln_Q_E'};
rv     = cellfun(row, vars);
assert(all(rv>0), 'wedge_measure: missing endo variable');
shocks = {'eps_i',         0.25, '100bp monetary (eps_i, impulse 0.25)'; ...
          'eps_lambdaN_LR',0.01, 'permanent +1% TFP (eps_lambdaN_LR one-off 0.01)'; ...
          'eps_g',         0.01, 'fiscal demand (eps_g, 0.01)'};
H = 200;

fid = fopen(fullfile(wdir,'wedge_results.txt'),'w');
pr = @(varargin) local_pr(fid, varargin{:});
pr('wedge_measure results -- demand-vs-VA wedge (sd_gap = yhat_E - yhat_au)');
pr('build: %s (saved au_pac_results.mat; REGIME=0 backward)', bdir);
pr('generated: %s   max|eig(T)|=%.9f   H=%d', datestr(now,'yyyy-mm-dd HH:MM:SS'), maxeig, H);
pr('All values x100 = %% (fraction-class variables).');
pr('');

out = struct(); qs = [1 2 4 8 12 20 40 80 120 200];
summary = cell(size(shocks,1),1);
for s = 1:size(shocks,1)
    js = col(shocks{s,1});
    assert(~isempty(js), 'wedge_measure: shock %s absent', shocks{s,1});
    P = zeros(H, numel(vars));
    x = R(:,js) * shocks{s,2};
    P(1,:) = x(rv)';
    for h = 2:H, x = T*x; P(h,:) = x(rv)'; end
    P = 100*P;   % fraction -> %

    pr('=== SHOCK %d: %s ===', s, shocks{s,3});
    pr('  %-14s %s', 'var \ Q', sprintf('%9d', qs));
    for k = 1:numel(vars)
        pr('  %-14s %s', vars{k}, sprintf('%+9.4f', P(qs,k)));
    end
    for k = 1:numel(vars)
        [~,q] = max(abs(P(:,k)));
        pr('  %-14s peak %+.4f%% @Q%-3d  H=40 %+.4f%%  H=200 %+.4f%%', ...
            vars{k}, P(q,k), q, P(40,k), P(200,k));
    end
    isd = find(strcmp(vars,'sd_gap')); iya = find(strcmp(vars,'yhat_au'));
    [msd,qsd] = max(abs(P(:,isd)));
    mya = max(abs(P(:,iya)));
    ratio = msd/mya;
    pr('  --> max|sd_gap| = %.4f%% @Q%d   sd_gap@H40 = %+.4f%%   @H200 = %+.4f%%   max|sd_gap|/max|yhat_au| = %.3f', ...
        msd, qsd, P(40,isd), P(200,isd), ratio);
    % convergence diagnostics on sd_gap (leak question)
    tail_move = P(200,isd) - P(150,isd);
    pr('  --> sd_gap tail: @H150 %+.5f%%  @H200 %+.5f%%  (move over last 50q %+.5f%%)', ...
        P(150,isd), P(200,isd), tail_move);
    pr('');
    out.(shocks{s,1}) = struct('size',shocks{s,2},'paths',P,'vars',{vars}, ...
        'max_sd',msd,'q_sd',qsd,'sd40',P(40,isd),'sd200',P(200,isd), ...
        'max_yhat_au',mya,'ratio',ratio);
    summary{s} = sprintf('  %-16s %9.4f  @Q%-4d %+9.4f %+9.4f %10.3f', ...
        shocks{s,1}, msd, qsd, P(40,isd), P(200,isd), ratio);
end

pr('=== SUMMARY TABLE (sd_gap in %%, x100) ===');
pr('  %-16s %9s  %-6s %9s %9s %10s', 'shock', 'max|sd|', 'atQ', 'sd@H40', 'sd@H200', 'sd/yhat_au');
for s = 1:size(shocks,1), pr('%s', summary{s}); end
fclose(fid);
type(fullfile(wdir,'wedge_results.txt'));
save(fullfile(wdir,'wedge_results.mat'),'out','maxeig','H');
fprintf('[wedge] DONE.\n');

function local_pr(fid, fmt, varargin)
    fprintf(fid, [fmt '\n'], varargin{:});
    fprintf([fmt '\n'], varargin{:});
end
