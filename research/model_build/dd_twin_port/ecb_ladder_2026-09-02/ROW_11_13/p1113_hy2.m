% p1113_hy2 -- (part 2: the row-7.4 pereq acceptance rule applied to the HY no-shock reference AND a shocked eps_i solve)
% p1113_hy -- ROW 11.13 Q4, run INSIDE the scratch clone (row 8.3 applied). MEASUREMENT ONLY.
% The HY no-shock reference (class_table_probe.m:332-364's idiom exactly) solved at au_s_rlong in
% {0, 0.5, 1.0, 1.5, 2.0} via set_param_value on ONE compile, then at 2.0 through pf_solve_pereq
% (the ruled fallback route) seeded as class_table_probe.m:299-310 does.
%   matlab -batch "SCR='<scratch>'; run('<this file>')"
assert(exist('SCR','var') == 1, 'set SCR first');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
set(0,'DefaultFigureVisible','off');
root = fullfile(SCR, 'auspac');
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
addpath(fullfile(root,'model')); addpath(fullfile(root,'gates'));
cd(fullfile(root,'model'));
global M_ options_ oo_ %#ok<GVMIS>
repf = '/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_13/p1113_hy2_report.txt';
fid = fopen(repf, 'w'); rep = @(varargin) fprintf(fid, varargin{:});
rep('ROW 11.13 HY PROBE (scratch %s) run stamp %s\n', SCR, char(datetime('now')));
T = 200;
pintxt = fileread(fullfile(SCR,'dynare','pins','CURRENT_IRF_PINS.txt'));
tk = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once'); eps_i_shock = str2double(tk{1});
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
enames = M_.endo_names; xnamesB = M_.exo_names;
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initH, innov0H, exonH, lastH, ~] = auspac_baseline(2*T);
ishkH = find(strcmp(exonH, 'res_AU_I_GAP'));
BinitH = zeros(numel(enames), M_.maximum_lag);
for i = 1:numel(enames), BinitH(i,:) = initH{enames{i}}(lastH-M_.maximum_lag+1:lastH).data; end
XallH = zeros(2*T, numel(xnamesB));
for j = 1:numel(xnamesB), XallH(:,j) = innov0H{xnamesB{j}}.data; end
b = build_joint_mce(struct('mode','hybrid','fin',true));
rep('HY built: mode=%s fin.on=%d fin.rlong=%d\n', b.mode, b.fin.on, b.fin.rlong);
dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
pn = cellstr(M_.param_names); r0 = M_.params(strcmp(pn, 'au_s_rlong'));
rep('au_s_rlong as compiled = %.6f\n\n', r0);

is_ = find(strcmp(M_.endo_names,'AU_S_GAP')); ib_ = find(strcmp(M_.endo_names,'AU_S_BAR'));
ipc = find(strcmp(M_.endo_names,'AU_PI_C')); irl = find(strcmp(M_.endo_names,'AU_RLONG_DIFF')); i10 = find(strcmp(M_.endo_names,'AU_I10Y_GAP'));
for v = [0 0.5 2.0]
    set_param_value('au_s_rlong', v);
    a0h = pf_map_auspac(enames, xnamesB, initH, lastH, BinitH, XallH, ishkH, eps_i_shock);
    mlP = a0h.mlP; q = mlP + [1 8 40 100 200];
    opt = struct('tolmode','relative','auxinit',true);
    [oo0, d0] = pf_solve_ramp(T, a0h, opt); route0 = 'RAMP';
    if ~(d0.ok && d0.relres < 1e-10)
        o2 = opt; o2.pereq = 0;
        [oo0, d0] = pf_solve_pereq(T, a0h, o2); route0 = sprintf('PEREQ-%s', d0.pereq_mode);
        acc0 = any(strcmp(d0.pereq_mode, {'CONVERGED','STALLED'})) && isfinite(d0.relres) && d0.relres < 1e-10;
    else
        acc0 = true;
    end
    rep('au_s_rlong %.2f NO-SHOCK route %s relres %.3e ACCEPTED(row-7.4 rule)=%d\n', v, route0, d0.relres, acc0);
    rep('   AU_S_GAP Q1/8/40/100/200 = %s\n   AU_PI_C = %s\n   AU_RLONG_DIFF = %s\n   AU_I10Y_GAP = %s\n', ...
        mat2str(oo0.endo_simul(is_,q),4), mat2str(oo0.endo_simul(ipc,q),4), mat2str(oo0.endo_simul(irl,q),4), mat2str(oo0.endo_simul(i10,q),4));
    if ~acc0, continue, end
    ARMS = shock_defs('class'); sh = ARMS(find(strcmp({ARMS.cert},'eps_i') & [ARMS.primary],1));
    a_arm = a0h; a_arm.ishk = find(ismember(xnamesB, sh.exo)); assert(numel(a_arm.ishk)==numel(sh.exo) && all(a0h.x2p(a_arm.ishk)>0));
    a_arm.shock = eps_i_shock; a_arm.shape = [1; zeros(T-1,1)];   % class_table_probe.m:385-395 (eps_i IMP = 0.25, R0 two-pass)
    rep('   arm exo = %s\n', strjoin(sh.exo, ','));
    b1 = opt; b1.shock = true; b1.guess = oo0.endo_simul;
    [oo1, d1] = pf_solve_ramp(T, a_arm, b1); route1 = 'RAMP';
    if ~(d1.ok && d1.relres < 1e-10)
        b2 = b1; b2.pereq = 0;
        [oo1, d1] = pf_solve_pereq(T, a_arm, b2); route1 = sprintf('PEREQ-%s', d1.pereq_mode);
        acc1 = any(strcmp(d1.pereq_mode, {'CONVERGED','STALLED'})) && isfinite(d1.relres) && d1.relres < 1e-10;
    else
        acc1 = true;
    end
    rer = (oo1.endo_simul(is_, mlP+(1:T)) + oo1.endo_simul(ib_, mlP+(1:T))) - (oo0.endo_simul(is_, mlP+(1:T)) + oo0.endo_simul(ib_, mlP+(1:T)));
    [tr, tq] = min(rer(1:60));
    rep('   eps_i SHOCKED route %s relres %.3e ACCEPTED=%d ; HY RER trough %+.4f @Q%d ; path Q1/2/4/8/12/20/40 = %s ; Q200 %+.4f\n\n', ...
        route1, d1.relres, acc1, tr, tq, mat2str(rer([1 2 4 8 12 20 40]),4), rer(200));
end
fclose(fid); fprintf('p1113_hy2: DONE\n');
