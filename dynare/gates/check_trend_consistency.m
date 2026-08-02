% check_trend_consistency.m -- DIAGNOSTIC stress gate: theta_dem = theta_dem_nmk = 0.
% Measures the permanent demand-vs-potential wedge each genuinely PERMANENT shock leaves
% in the identity gaps (yhat_nm_dem / yhat_nmk_dem / yhat_au / sd_gap) once the
% demand->potential error-corrections are switched off. A wedge is a FINDING, never a
% FAIL: hard assertions are mechanical only (solved / backward / SS residual / no
% EXPLOSIVE root). Extra UNIT roots under the override are EXPECTED (+~5: two severed
% cointegrations + three tilt AR(1-theta_dem) roots reaching 1) -- do NOT BK-count.
% NOT part of the register S3 standing battery. Workstream C reads the TC|/KX| lines
% (research/weight_closure_2026-08-02/); the eps_wdr THETA0 row is the kappa_xq anchor wedge.
%
% theta_dem=0 configuration is an IN-MEMORY counterfactual (M_.params override, restored
% before exit) -- never written to au_pac.mod, never proposed as production. It does not
% re-litigate register S1.-4 (theta_dem=0.05 ADOPTED FINAL FORM, ECB-BASE growth accelerator).
%
% Concurrency: NEVER run this concurrently with any other gate/pin/diagnostic -- all share
%   dynare/au_pac/ and +au_pac/ written next to au_pac.mod; concurrent runs produce bogus
%   results (register S3.H hazard).
% CWD: runs with CWD=dynare/ (matlab -sd dynare -batch "check_trend_consistency");
%   dynare/startup.m puts gates/ on the path -- do NOT add subfolder prefixes to the
%   invocation. The report path below self-locates (fileparts(mfilename)) per CLAUDE.md.
% Report != proof of run: the header line below stamps timestamp + dims + the LIVE
%   pre-override theta_dem/theta_dem_nmk values -- re-run if those don't match model_facts.
%
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_trend_consistency"
% Env:  PERMTRENDS=1 adds rho:=1 permanent-variant rows for eps_hstar/eps_lfpstar (not yet wired below)
%       AUSPAC_TC_TOLA / AUSPAC_TC_TOLD override the diagnostic thresholds (% and %/q).

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;                                  % never grade a stale workspace (check_bk.m:21)
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr;
ys = oo_.dr.ys;                                % the SS actually used (check_bk_var.m:21-25)
maxres0 = assert_ss_resid(M_, oo_, 'tol',1e-6, 'label','check_trend_consistency/base', 'assert',false);

% --- backward-regime guard: T/R construction below is only valid for REGIME=0 ---
yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
assert(max(abs(g1(:, 2*n+1:3*n)), [], 'all') < 1e-10, ...
    'check_trend_consistency: model is not purely backward -- run only under REGIME=0');

[T0,R0] = buildTR(M_, ys, n, ne);

% --- override theta_dem + theta_dem_nmk -> 0, re-solve, restore-safe ---
ip1 = find(strcmp(M_.param_names,'theta_dem'),1);
ip2 = find(strcmp(M_.param_names,'theta_dem_nmk'),1);
assert(~isempty(ip1) && ~isempty(ip2), 'theta_dem / theta_dem_nmk not found in M_.param_names');
old1 = M_.params(ip1); old2 = M_.params(ip2);

% Restore discipline: M_ is a script-workspace variable under -batch, not a true MATLAB
% global, so an onCleanup handle capturing a nested function that reads `global M_` would
% not see this workspace's M_. Use try/catch around every override-dependent step instead:
% the guarantee (restore before exit, on ANY path) is the requirement, the mechanism is not.
try
    M_.params(ip1) = 0; M_.params(ip2) = 0;
    [T1,R1] = buildTR(M_, ys, n, ne);
    maxres1 = assert_ss_resid(M_, oo_, 'tol',1e-6, 'label','check_trend_consistency/theta0', 'assert',false);
catch ME
    M_.params(ip1) = old1; M_.params(ip2) = old2;
    rethrow(ME);
end
M_.params(ip1) = old1; M_.params(ip2) = old2;   % restored on the normal path too

% --- eigen summaries (explosive threshold = 1+1e-6, check_bk_var.m:108 / check_bk.m:47) ---
ev0 = abs(eig(T0)); ev1 = abs(eig(T1));
s0 = eigsum(ev0); s1 = eigsum(ev1);

% --- permanent-shock set (laws verified in the spec; sizes = economic impulses) ---
rho_pop = M_.params(find(strcmp(M_.param_names,'rho_pop'),1));
shocks = { ...  % name, impulse, note
  'eps_lambdaN_LR', 0.01,               '+1% permanent lambdaN (RW :2879)'; ...
  'eps_gprod',      0.01,               '+1% global productivity composite (:2879 + :3235)'; ...
  'eps_pop_bar',    0.01*(1-rho_pop),   '+1% permanent population level (AR growth :3688)'; ...
  'eps_tot_perm',   10.0,               '+10% permanent commodity trend (RW :2500, pct-class)'; ...
  'eps_wdr',        0.01,               '+1% permanent world-demand LEVEL (:3235->:3237) [kappa_xq row]'; ...
  'eps_e_perm',     1.0,                '+1% permanent NOMINAL FX (RW :2836) [neutrality row]'};

vars  = {'yhat_nm_dem','yhat_nmk_dem','yhat_au','sd_gap'};
iv    = cellfun(@(v) find(strcmp(M_.endo_names,v),1), vars);
assert(all(iv > 0), 'a recorded variable is missing from M_.endo_names (rename?)');
idem  = find(strcmp(M_.endo_names,'ln_Q_nm_dem'),1);
ipot  = find(strcmp(M_.endo_names,'ln_QN_nm'),1);
wqnnm = M_.params(find(strcmp(M_.param_names,'w_qn_nm'),1));
H = 200; TOLA = envnum('AUSPAC_TC_TOLA', 0.01); TOLD = envnum('AUSPAC_TC_TOLD', 2e-4);
kxq = [1 4 8 20 40 100 150 200];

TC = {}; KX = {}; TR = {};
cfgs = {'BASE', T0, R0; 'THETA0', T1, R1};
for k = 1:size(shocks,1)
    j = find(strcmp(M_.exo_names, shocks{k,1}),1);
    if isempty(j), TC{end+1} = sprintf('TC|%s|(shock absent)', shocks{k,1}); continue; end
    prod_zero = true;
    for c = 1:2
        T = cfgs{c,2}; R = cfgs{c,3};
        Y = zeros(n,H); Y(:,1) = R(:,j)*shocks{k,2};
        for t = 2:H, Y(:,t) = T*Y(:,t-1); end
        cls = 'SETTLED-ZERO'; f = '';
        for v = 1:4
            s = Y(iv(v),:)*100;                       % fraction-class -> %
            a = mean(s(180:200)); pf = polyfit(150:200, s(150:200), 1); d = pf(1);
            if abs(d) >= TOLD, cls = 'DRIFTING';
            elseif abs(a) >= TOLA && ~strcmp(cls,'DRIFTING'), cls = 'SETTLED-WEDGE'; end
            f = [f sprintf('|%s=%+.6e/%+.3e', vars{v}, a, d)]; %#ok<AGROW>
            if c == 1 && (abs(a) >= TOLA || abs(d) >= TOLD), prod_zero = false; end
        end
        TC{end+1} = sprintf('TC|%s|%+.6g|%s%s|%s', shocks{k,1}, shocks{k,2}, cfgs{c,1}, f, cls);
        if c == 2 && any(strcmp(shocks{k,1}, {'eps_wdr','eps_gprod'}))
            for q = kxq
                dem = Y(idem,q)*100; pot = wqnnm*Y(ipot,q)*100;
                KX{end+1} = sprintf('KX|%s|Q=%d|dem=%+.6e|pot=%+.6e|wedge=%+.6e|yhat_nm_dem=%+.6e', ...
                    shocks{k,1}, q, dem, pot, dem-pot, Y(iv(1),q)*100);
            end
        end
    end
    vt = 'INFO'; if prod_zero, vt = 'PASS'; end
    TR{end+1} = sprintf('TREND %s: %s  (BASE settled-zero=%d; THETA0 wedge measured above)', shocks{k,1}, vt, prod_zero);
end
% (PERMTRENDS=1 optional block: rho_hstar:=1 / rho_lfpstar:=1 + theta0, impulse 0.01,
%  derive_supply_pins.m:49-58 pattern -- same TC|/TREND emission; not yet wired, default OFF.)

% --- mechanical verdict + report ---
expl0 = sum(ev0 > 1 + 1e-6); expl1 = sum(ev1 > 1 + 1e-6);
gate_ok = (maxres0 < 1e-6) && (maxres1 < 1e-6) && (expl0 == 0) && (expl1 == 0);
gs = 'FAIL'; if gate_ok, gs = 'PASS'; end
L = {};
L{end+1} = '========== check_trend_consistency (theta_dem=0 stress, DIAGNOSTIC) ==========';
L{end+1} = sprintf('run: %s   model: %s  %d endo / %d exo / %d param   REGIME=0', datestr(now,31), M_.fname, n, ne, M_.param_nbr);
L{end+1} = sprintf('live params: theta_dem=%.6g (au_pac.mod:1545)  theta_dem_nmk=%.6g (:1785)   H=%d  TOLA=%.3g%%  TOLD=%.3g%%/q', old1, old2, H, TOLA, TOLD);
L{end+1} = sprintf('config BASE  : max|eig|=%.8f n_unit=%d n_expl=%d maxres=%.3e', s0.mx, s0.nu, expl0, maxres0);
L{end+1} = sprintf('config THETA0: max|eig|=%.8f n_unit=%d n_expl=%d maxres=%.3e', s1.mx, s1.nu, expl1, maxres1);
L{end+1} = sprintf('unit-root delta: %+d (expected ~ +5: 2 severed cointegrations + 3 tilts)', s1.nu - s0.nu);
L{end+1} = ['top-10 |eig| BASE  : ' sprintf('%.8f ', s0.top)];
L{end+1} = ['top-10 |eig| THETA0: ' sprintf('%.8f ', s1.top)];
L{end+1} = '--- consistency matrix (asym = mean Q180-200, %; drift = slope Q150-200, %/q) ---';
L = [L, TC, {'--- kappa_xq decomposition (THETA0; dem=ln_Q_nm_dem, pot=w_qn_nm*ln_QN_nm, %) ---'}, KX, TR];
L{end+1} = sprintf('GATE (mechanical only): ss_base=%d ss_theta0=%d expl_base=%d expl_theta0=%d => %s', maxres0<1e-6, maxres1<1e-6, expl0, expl1, gs);
L{end+1} = '================================================================================';
txt = strjoin(L, '\n'); fprintf('\n%s\n', txt);
rpt = fullfile(fileparts(mfilename('fullpath')), 'check_trend_consistency_report.txt');
fid = fopen(rpt,'w'); fprintf(fid,'%s\n',txt); fclose(fid);

assert(gate_ok, 'check_trend_consistency MECHANICAL FAIL: ss_base=%d ss_theta0=%d expl_base=%d expl_theta0=%d (a THETA0 explosive root would contradict the loop-safe-at-0.05 adoption record, register 1.-4)', ...
    maxres0<1e-6, maxres1<1e-6, expl0, expl1);
fprintf('check_trend_consistency GATE PASSED (mechanical); see report for wedge findings.\n');

function [T,R] = buildTR(M_, ys, n, ne)        % derive_supply_pins.m:27-33 verbatim
    yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
    g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    J0 = g1(:, n+1:2*n); Jm1 = g1(:, 1:n); Jexo = g1(:, 3*n+1:3*n+ne);
    T = -(J0 \ Jm1); R = -(J0 \ Jexo);
end
function s = eigsum(ev)
    s.mx = max(ev); s.nu = sum(abs(ev - 1) <= 1e-6);
    ev = sort(ev,'descend'); s.top = ev(1:min(10,numel(ev)));
end
function v = envnum(nm, d)
    v = str2double(getenv(nm)); if isnan(v), v = d; end
end
