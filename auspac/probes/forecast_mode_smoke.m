% forecast_mode_smoke -- ROW 12.2: the backward AUSPAC's FORECASTING MODE, smoke-tested with ONE conditional path.
% ECB-MC's operational mode is an add-factored backward projection: residuals inverted on history and carried forward on the hosts
% (auspac_baseline's default res_carry = 'hosts', res_window 12, res_decay 1.0 -- read back from `desc`, never typed), exogenous trend drivers
% extrapolated at their own measured drift (opts.trend, default true). A CONDITIONAL projection imposes a path on one endogenous variable by
% inverting that variable's own residual period by period, which is exact for a backward model whose equation for the variable carries its
% residual additively. Here: the policy-rate gap held at +0.25 %/q (100 bp annualised) above its unconditional projection for 4 quarters.
%
% WALLS (smoke, not economics): (S1) the unconditional projection is finite over 40q; (S2) the conditional path is hit to 1e-10 in every
% conditioned quarter; (S3) outside the conditioning window the residual is the unconditional one (only the named residual moved);
% (S4) the conditioned run's GDP and CPI responses are finite and differ from the unconditional run. Writes probes/forecast_mode_smoke_report.txt.
% Run from the repo root.
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare')); dynare_config; set(0,'DefaultFigureVisible','off');
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'model')); addpath(fullfile(root,'scenario'));
cd(fullfile(root,'model')); global M_ options_ oo_ %#ok<GVMIS>
fid = fopen(fullfile(root,'probes','forecast_mode_smoke_report.txt'),'w'); rep = @(varargin) fprintf(fid, varargin{:});
rep('forecast_mode_smoke -- ROW 12.2 (backward auspac, add-factored projection)\nrun stamp: %s\n', datestr(now,'yyyy-mm-dd HH:MM:SS'));
H = 40; NC = 4; PATH = 0.25;
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[init, innov0, exon, last, desc] = auspac_baseline(H);
rep('baseline: res_carry=%s res_window=%d res_decay=%.3g trend=%d (READ from auspac_baseline''s desc)\n', desc.res_carry, desc.res_window, desc.res_decay, desc.trend);
sim0 = auspac_simul_bw(init, H, innov0, [2 9 0]);   % ROW SB (R449, confirmed R452): the production wrapper, block-recursive fallback first
rs = (last+1):(last+H);
S1 = all(isfinite(sim0.AU_YER(rs).data)) && all(isfinite(sim0.AU_I_GAP(rs).data));
rep('S1 unconditional projection finite over %dq : %d\n', H, S1);

% ---- conditional: AU_I_GAP = unconditional + PATH for quarters 1..NC. ROW DH6.1 (register §1.-675): the loop is auspac/scenario/condition_path.m,
% the one copy (Check SCN S1); beliefs 'naive' is EXPLICIT because this smoke was recorded with the live residual only (the tool's default is 'partnered', R132).
j = find(strcmp(exon, 'res_AU_I_GAP')); assert(~isempty(j), 'res_AU_I_GAP not an exogenous');
X0 = innov0.data; target = sim0.AU_I_GAP(rs).data; target(1:NC) = target(1:NC) + PATH;
[s1, X, info] = condition_path(init, H, innov0, exon, last, sim0, struct('var', 'AU_I_GAP', 'instr', 'res_AU_I_GAP', 'mode', 'delta', 'path', PATH*ones(NC, 1), 'window', [1 NC]), struct('beliefs', 'naive'));
hit = info.leg(1).hit; S2 = info.leg(1).S2;
rep('S2 conditioned AU_I_GAP path hit in Q1..Q%d: max miss %.3e : %d\n', NC, hit, S2);
dX = X - X0; S3 = info.leg(1).S3;
rep('S3 only res_AU_I_GAP moved, only in the conditioning window : %d\n', S3);
dy = 100*(log(s1.AU_YER(rs).data) - log(sim0.AU_YER(rs).data));
dp = s1.AU_PI_C(rs).data - sim0.AU_PI_C(rs).data;
S4 = all(isfinite(dy)) && all(isfinite(dp)) && max(abs(dy)) > 0;
rep('S4 conditioned vs unconditional finite and different : %d\n', S4);
rep('   GDP %% dev Q1/Q4/Q8/Q12/Q20: %s\n', mat2str(dy([1 4 8 12 20])', 4));
rep('   CPI qtr pp dev Q1/Q4/Q8/Q12/Q20: %s\n', mat2str(dp([1 4 8 12 20])', 4));
rep('   add-factors imposed on res_AU_I_GAP Q1..Q%d: %s\n', NC, mat2str(dX(1:NC, j)', 4));
ok = S1 && S2 && S3 && S4;
rep('\nFORECAST MODE SMOKE: %s\n', ternary_(ok, 'PASS', 'FAIL'));
fclose(fid); fprintf('done\n');
function v = ternary_(c, a, b), if c, v = a; else, v = b; end, end
