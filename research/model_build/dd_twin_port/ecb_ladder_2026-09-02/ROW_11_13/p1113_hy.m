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
repf = '/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_13/p1113_hy_report.txt';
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
for v = [0 0.5 1.0 1.5 2.0]
    set_param_value('au_s_rlong', v);
    a0h = pf_map_auspac(enames, xnamesB, initH, lastH, BinitH, XallH, ishkH, eps_i_shock);
    opt = struct('tolmode', 'relative', 'auxinit', true);
    try
        [oo0, d0] = pf_solve_ramp(T, a0h, opt);
        extra = ''; if isfield(d0, 'rampfail'), extra = sprintf(' rampfail at T=%s', mat2str(d0.rampfail)); end
        rep('ramp  au_s_rlong %.2f : ok=%d relres=%.3e%s\n', v, d0.ok, d0.relres, extra);
        if d0.ok
            is_ = find(strcmp(M_.endo_names, 'AU_S_GAP')); ip_ = find(strcmp(M_.endo_names, 'AU_PI_C'));
            rep('        no-shock AU_S_GAP Q1/Q40/Q200 = %+.4f %+.4f %+.4f ; AU_PI_C Q1/Q40/Q200 = %+.4f %+.4f %+.4f\n', ...
                oo0.endo_simul(is_, a0h.mlP+[1 40 200]), oo0.endo_simul(ip_, a0h.mlP+[1 40 200]));
        end
    catch e
        rep('ramp  au_s_rlong %.2f : THREW %s\n', v, e.message);
    end
end
set_param_value('au_s_rlong', 2.0);
a0h = pf_map_auspac(enames, xnamesB, initH, lastH, BinitH, XallH, ishkH, eps_i_shock);
try
    [~, dp] = pf_solve_pereq(T, a0h, struct('tolmode', 'relative', 'auxinit', true));
    rep('\npereq au_s_rlong 2.00 : ok=%d relres=%.3e mode=%s iter=%g\n', dp.ok, dp.relres, string(getfield_or(dp,'mode','?')), getfield_or(dp,'iter',NaN));
catch e
    rep('\npereq au_s_rlong 2.00 : THREW %s\n', e.message);
end
fclose(fid); fprintf('p1113_hy: DONE\n');
function v = getfield_or(s, f, d), if isfield(s, f), v = s.(f); else, v = d; end, end
