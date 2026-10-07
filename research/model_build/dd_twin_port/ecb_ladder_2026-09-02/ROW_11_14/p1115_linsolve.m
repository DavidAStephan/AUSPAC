% p1115_linsolve -- ROW 11.15 M5: is the PF eps_i stall Dynare's lin_solve SHORT-CIRCUIT?
% lin_solve.m (Dynare 7.0, perfect-foresight-models/lin_solve.m:39-42) returns x = 0 whenever
% norm(b,2) < sqrt(eps) = 1.49e-8, an ABSOLUTE test. pf_solve_auspac's 'relative' stopping wall is
% dynatol.f = 1e-13*max|endo|. If an iterate lands with norm(res,Inf) >= dynatol.f but
% norm(res,2) < sqrt(eps), every later Newton step is ZERO -- which would reproduce M4's
% "identical to the digit at maxit 5/20/50/200". Tested, not argued: (1) the norms at the stalled
% iterate; (2) lin_solve's own return there (control: it must be exactly 0 if the hypothesis holds);
% (3) manual Newton steps dy = -(J\res) on the same stacked system, relres after each; (4) how far
% the polished path moves from the stalled one on the reported legs. MEASUREMENT ONLY; runs on a
% scratch clone (SCR), writes only its report. LAB names the clone (base B1115 / 11.14 S1114).
assert(exist('SCR','var') == 1 && exist('LAB','var') == 1);
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fullfile(SCR,'auspac'); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'model')); addpath(fullfile(root,'gates'));
cd(fullfile(root,'model')); global M_ options_ oo_ %#ok<GVMIS>
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab/perfect-foresight-models');
fid = fopen(sprintf('/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_14/p1115_linsolve_report_%s.txt', LAB),'w');
rep = @(varargin) fprintf(fid, varargin{:});
rep('p1115_linsolve  LAB=%s  SCR=%s\nconsumption_joint_mce.mod sha1: ', LAB, SCR);
[~, h] = system(sprintf('shasum %s | cut -c1-40', fullfile(root,'model','consumption_joint_mce.mod'))); rep('%s', h);
T = 200; ARMS = shock_defs('class'); sh = ARMS(find(strcmp({ARMS.cert},'eps_i') & [ARMS.primary],1));
S0 = pf_exhibit_setup(T);
b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul; [oo0, d0] = pf_solve_auspac(T, S0.a, b0);
rep('no-shock: ok %d relres %.3e absres %.3e tolf %.3e\n', d0.ok, d0.relres, d0.absres, d0.tolf);
a = S0.a; a.ishk = find(ismember(S0.xnames, sh.exo)); a.shock = 0.25; a.shape = [1; zeros(T-1,1)];
b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul; [oo1, d1] = pf_solve_auspac(T, a, b1);
rep('eps_i harness solve: ok %d iter %g relres %.3e @ %s Q%d | absres %.3e @ %s Q%d | tolf %.3e\n', ...
    d1.ok, d1.iter, d1.relres, d1.releq, d1.relper, d1.absres, d1.eq, d1.per, d1.tolf);

ny = M_.endo_nbr; mlP = a.mlP;
stk = @(o) perfect_foresight_problem(reshape(o.endo_simul(:, mlP+(1:T)), [], 1), o.endo_simul(:, mlP), ...
            o.endo_simul(:, mlP+T+1), o.exo_simul, M_.params, o.steady_state, T, M_, options_);
[res, J] = stk(oo1);
rep('\n(1) at the harness''s final iterate: norm(res,Inf) %.3e  norm(res,2) %.3e  sqrt(eps) %.3e  dynatol.f %.3e\n', ...
    norm(res,Inf), norm(res,2), sqrt(eps), d1.tolf);
rep('    dead zone [norm_inf >= tolf AND norm_2 < sqrt(eps)]: %d\n', norm(res,Inf) >= d1.tolf && norm(res,2) < sqrt(eps));
opts = options_; opts.stack_solve_algo = 0;
xl = lin_solve(J, res, opts);
rep('(2) lin_solve(J,res) returns: numel %d, norm %.3e   (hypothesis => scalar 0)\n', numel(xl), norm(xl));
xd = J \ res;
rep('    J\\res directly: norm %.3e, norm Inf %.3e\n', norm(xd), norm(xd,Inf));

rep('\n(3) manual Newton on the same stacked system (dy = -(J\\res), mldivide, no short-circuit)\n');
oo2 = oo1;
for k = 1:4
    [res, J] = stk(oo2);
    dy = -(J \ res);
    oo2.endo_simul(:, mlP+(1:T)) = oo2.endo_simul(:, mlP+(1:T)) + reshape(dy, ny, T);
    r = pf_resid_auspac(oo2, T, a);
    [res2, ~] = stk(oo2);
    rep('   step %d: |dy|inf %.3e -> absres %.3e @ %s Q%d, norm2 %.3e, relres %.3e @ %s Q%d\n', ...
        k, norm(dy,Inf), r.absres, r.eq, r.per, norm(res2,2), r.relres, r.releq, r.relper);
end

rep('\n(4) polished minus stalled, max over Q1..Q200, on the reported legs\n');
en = M_.endo_names;
for nm = {'AU_S_GAP','AU_PI_C','AU_PQ_NM_CYC','AU_I_GAP','AU_COE','AU_WB_L','AU_HH_DIR','AU_YER'}
    ix = find(strcmp(en, nm{1}), 1); if isempty(ix), continue; end
    dv = oo2.endo_simul(ix, mlP+(1:T)) - oo1.endo_simul(ix, mlP+(1:T));
    rep('   %-14s max|diff| %.3e   (level scale %.3e)\n', nm{1}, max(abs(dv)), max(abs(oo1.endo_simul(ix, mlP+(1:T)))));
end
fclose(fid); fprintf('done\n');
