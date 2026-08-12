% run_variant.m -- A2-closure experiment driver (scratch harness; repo is READ-ONLY).
%
% Usage:
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd <variant_dir> -batch \
%     "addpath('/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/477db416-5e95-4227-a260-1e4ab371f049/scratchpad/a2close'); run_variant"
% where <variant_dir> is a full copy of the repo's dynare/ tree (au_pac.mod at its root).
% MATLAB's -sd triggers the variant's own startup.m (adds gates/ etc. to the path, so
% assert_ss_resid resolves). Regime override: DYN_FLAGS="-DREGIME=N" (default -DREGIME=0),
% same mechanism as gates/check_bk.m (flags = getenv('DYN_FLAGS')).
%
% Outputs (written into the variant dir): results.mat, results.txt.
%
% Machinery is copied from gates/check_bk_var.m and pins/repin_irf.m (REGIME=0 is purely
% backward: no BK decision rule; the stability object is T = -J0\Jm1 from the sparse
% dynamic Jacobian, IRFs are Y(:,1)=R(:,j)*size; Y(:,t)=T*Y(:,t-1)).
% Supply shock choice (documented): eps_lambdaN_LR one-off 0.01 = permanent +1%
% labour-augmenting TFP level (ln_lambdaN_LR is a random walk, so a one-off IS the
% permanent step) -- the same "Exp 3" shock repin_irf.m uses for the supply pins; cleaner
% than eps_pop_bar (needs 0.01*(1-rho_pop) cumulation) or eps_hstar (needs a rho_hstar:=1
% parameter override).

vdir = pwd;
fprintf('[run_variant] variant dir = %s\n', vdir);
assert(exist(fullfile(vdir,'au_pac.mod'),'file')==2, 'run_variant: no au_pac.mod in %s', vdir);

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS');
if isempty(flags), flags = '-DREGIME=0'; end
fprintf('[run_variant] dynare flags: %s\n', flags);
clear oo_ M_;
% noclearall: dynare's default 'clear all' would wipe vdir/flags, which are used below
% (repin_irf.m runs with noclearall for the same reason; check_bk_var.m needs nothing
% from before its call so it omits it). No 'fast': always re-preprocess the variant.
eval(['dynare au_pac.mod ' flags ' nograph noclearall']);

n  = M_.endo_nbr; ne = M_.exo_nbr;
ys = oo_.dr.ys;

% --- steady state residual (check_bk_var.m convention) ---
maxres = assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'run_variant', 'assert', false);
ss_ok  = maxres < 1e-6;

% --- linearised backward transition (exact copy of check_bk_var.m lines 33-44) ---
yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1  = g1(:,        1 :   n);
J0   = g1(:,    n + 1 : 2*n);
Jp1  = g1(:,  2*n + 1 : 3*n);
Jexo = g1(:,  3*n + 1 : 3*n + ne);

backward = max(abs(Jp1(:))) < 1e-10;
assert(backward, 'run_variant: model is NOT purely backward under flags "%s"; this harness only supports REGIME=0.', flags);
T = -(J0 \ Jm1);
R = -(J0 \ Jexo);
ev        = abs(eig(T));
maxeig    = max(ev);
unit_tol  = 1e-6;
n_unit    = sum(abs(ev - 1) < unit_tol);        % unit roots (I(1) accumulators)
ev_ex     = ev(abs(ev - 1) >= unit_tol);
maxeig_ex = max(ev_ex);                          % max |eig| EXCLUDING unit roots
eig_ok    = maxeig <= 1 + 1e-6;                  % check_bk_var predicate: bounded, unit roots OK
bk_pass   = backward && ss_ok && eig_ok;

% --- IRF machinery (repin_irf.m convention) ---
row = @(v) find(strcmp(M_.endo_names,v),1);
col = @(s) find(strcmp(M_.exo_names,s),1);
H   = 200;
irfpath = @(rv,cs,tgt) local_irf(T,R,rv,cs,tgt,H);

% --- (b) 100bp eps_i monetary IRF (ti=0.25, repin_irf convention) ---
ti = 0.25;
mon_vars = {'yhat_au','ln_c_level','ln_ib_level_nm','ln_ih_level','ln_n_level_nm'};
mon = struct();
for k = 1:numel(mon_vars)
    v = mon_vars{k}; rv = row(v);
    assert(~isempty(rv), 'run_variant: variable %s not in model', v);
    mon.(v) = irfpath(rv, col('eps_i'), ti);     % fraction-class, x100 -> %
end
yhat = 100*mon.yhat_au;
[~,yq] = max(abs(yhat)); yhat_peak = yhat(yq);
pi_au_v = irfpath(row('pi_au'), col('eps_i'), ti);   % percent-class %/q, NO x100
[~,pq] = max(abs(pi_au_v)); pi_au_peak = pi_au_v(pq);

% --- (c) permanent supply shock: eps_lambdaN_LR one-off 0.01 (+1% perm TFP level) ---
supply_shock = 'eps_lambdaN_LR'; supply_size = 0.01;
js = col(supply_shock);
assert(~isempty(js), 'run_variant: supply shock %s absent from this build', supply_shock);
pairs = { ...  % {target, level} -- wedge(t) = target(t-1) - level(t-1), the model's own
    'c_hat',  'ln_c_level';   ...  % ECM disequilibrium term b0_x*(target(-1)-level(-1))
    'ib_hat', 'ln_ib_level_nm'; ...
    'ih_hat', 'ln_ih_level';  ...
    'n_hat',  'ln_n_level_nm'};
supply = struct();
for k = 1:size(pairs,1)
    tgt = irfpath(row(pairs{k,1}), js, supply_size);
    lvl = irfpath(row(pairs{k,2}), js, supply_size);
    wedge = [0; tgt(1:end-1)] - [0; lvl(1:end-1)];   % target(-1)-level(-1); Q1 pre-shock = 0
    supply.(pairs{k,1}) = struct('target',tgt,'level',lvl,'wedge',wedge);
end
supply_lnQ = irfpath(row('ln_Q'), js, supply_size);

% --- report ---
fid = fopen(fullfile(vdir,'results.txt'),'w');
pr = @(varargin) local_pr(fid, varargin{:});
pr('run_variant results  |  variant: %s', vdir);
pr('flags: %s   generated: %s', flags, datestr(now,'yyyy-mm-dd HH:MM:SS'));
pr('');
pr('(a) STABILITY (REGIME=0 backward gate objects, check_bk_var.m convention)');
pr('  backward (max|Jp1|<1e-10)      : %d', backward);
pr('  max|static resid @ dr.ys|      : %.3e  [<1e-6 => ss_ok=%d]', maxres, ss_ok);
pr('  max|eig(T)|                    : %.9f', maxeig);
pr('  unit roots (|ev-1|<1e-6)       : %d', n_unit);
pr('  max|eig(T)| excl. unit roots   : %.9f', maxeig_ex);
pr('  BK/stability                   : %s', local_pf(bk_pass));
pr('');
pr('(b) 100bp eps_i monetary IRF (impulse 0.25, H=%d)', H);
pr('  yhat_au peak %+.4f%% @Q%d', yhat_peak, yq);
pr('  pi_au   peak %+.4f %%/q @Q%d', pi_au_peak, pq);
for k = 1:numel(mon_vars)
    v = mon_vars{k}; y = 100*mon.(v);
    [~,q] = max(abs(y));
    pr('  %-15s peak %+.4f%% @Q%-3d  H=40 %+.4f%%  H=200 %+.4f%%', v, y(q), q, y(40), y(200));
end
pr('');
pr('(c) permanent supply shock: %s one-off %.3f (permanent +1%% labour-augmenting TFP level;', supply_shock, supply_size);
pr('    ln_lambdaN_LR is a random walk so the one-off IS the permanent step -- repin_irf.m Exp 3 choice)');
pr('  ln_Q: @Q40 %+.4f%%  @Q200 %+.4f%%', 100*supply_lnQ(40), 100*supply_lnQ(200));
pr('  PAC wedges w(t)=target(t-1)-level(t-1) (the ECM disequilibrium term), x100 = %%:');
qs = [1 2 4 8 20 40 100 200];
pr('  %-8s %s', 'block', sprintf('Q%-4d    ', qs));
for k = 1:size(pairs,1)
    w = 100*supply.(pairs{k,1}).wedge;
    pr('  %-8s %s', pairs{k,1}, sprintf('%+8.4f ', w(qs)));
    lv = 100*supply.(pairs{k,1}).level;
    pr('    level  %s', sprintf('%+8.4f ', lv(qs)));
end
fclose(fid);
type(fullfile(vdir,'results.txt'));

results = struct('vdir',vdir,'flags',flags,'backward',backward,'ss_ok',ss_ok, ...
    'maxres',maxres,'maxeig',maxeig,'maxeig_ex_unit',maxeig_ex,'n_unit',n_unit, ...
    'bk_pass',bk_pass,'H',H,'mon',mon,'yhat_peak',yhat_peak,'yhat_peak_q',yq, ...
    'pi_au_peak',pi_au_peak,'pi_au_peak_q',pq,'pi_au_path',pi_au_v, ...
    'supply_shock',supply_shock,'supply_size',supply_size,'supply',supply, ...
    'supply_lnQ',supply_lnQ,'endo_names',{M_.endo_names},'exo_names',{M_.exo_names});
save(fullfile(vdir,'results.mat'),'results');
fprintf('[run_variant] DONE. bk_pass=%d  yhat_au peak %+.4f%% @Q%d  pi_au peak %+.4f %%/q @Q%d\n', ...
    bk_pass, yhat_peak, yq, pi_au_peak, pq);

function y = local_irf(T,R,rv,cs,tgt,H)
    y = zeros(H,1); x = R(:,cs)*tgt; y(1) = x(rv);
    for h = 2:H, x = T*x; y(h) = x(rv); end
end
function local_pr(fid, fmt, varargin)
    fprintf(fid, [fmt '\n'], varargin{:});
end
function s = local_pf(ok)
    if ok, s = 'PASS'; else, s = 'FAIL'; end
end
