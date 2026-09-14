% forecast_mode_smoke -- ROW 12.2: the backward twin's FORECASTING MODE, smoke-tested with ONE conditional path.
% ECB-MC's operational mode is an add-factored backward projection: residuals inverted on history and carried forward on the hosts
% (twin_baseline's default res_carry = 'hosts', res_window 12, res_decay 1.0 -- read back from `desc`, never typed), exogenous trend drivers
% extrapolated at their own measured drift (opts.trend, default true). A CONDITIONAL projection imposes a path on one endogenous variable by
% inverting that variable's own residual period by period, which is exact for a backward model whose equation for the variable carries its
% residual additively. Here: the policy-rate gap held at +0.25 %/q (100 bp annualised) above its unconditional projection for 4 quarters.
%
% WALLS (smoke, not economics): (S1) the unconditional projection is finite over 40q; (S2) the conditional path is hit to 1e-10 in every
% conditioned quarter; (S3) outside the conditioning window the residual is the unconditional one (only the named residual moved);
% (S4) the conditioned run's GDP and CPI responses are finite and differ from the unconditional run. Writes probes/forecast_mode_smoke_report.txt.
% Run from the repo root.
root = fileparts(fileparts(mfilename('fullpath')));
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'model'));
cd(fullfile(root,'model')); global M_ options_ oo_ %#ok<GVMIS>
fid = fopen(fullfile(root,'probes','forecast_mode_smoke_report.txt'),'w'); rep = @(varargin) fprintf(fid, varargin{:});
rep('forecast_mode_smoke -- ROW 12.2 (backward twin, add-factored projection)\nrun stamp: %s\n', datestr(now,'yyyy-mm-dd HH:MM:SS'));
H = 40; NC = 4; PATH = 0.25;
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[init, innov0, exon, last, desc] = twin_baseline(H);
rep('baseline: res_carry=%s res_window=%d res_decay=%.3g trend=%d (READ from twin_baseline''s desc)\n', desc.res_carry, desc.res_window, desc.res_decay, desc.trend);
sim0 = simul_backward_model(init, H, innov0);
rs = (last+1):(last+H);
S1 = all(isfinite(sim0.AU_YER(rs).data)) && all(isfinite(sim0.AU_I_GAP(rs).data));
rep('S1 unconditional projection finite over %dq : %d\n', H, S1);

% ---- conditional: AU_I_GAP = unconditional + PATH for quarters 1..NC, by sequential residual inversion
j = find(strcmp(exon, 'res_AU_I_GAP')); assert(~isempty(j), 'res_AU_I_GAP not an exogenous');
X = innov0.data; X0 = X;
target = sim0.AU_I_GAP(rs).data; target(1:NC) = target(1:NC) + PATH;
for q = 1:NC
    for it = 1:3                                           % the equation is linear in its residual: one pass is exact, two confirm
        s = simul_backward_model(init, H, dseries(X, last+1, exon));
        miss = target(q) - s.AU_I_GAP(rs(q)).data;
        X(q, j) = X(q, j) + miss;
    end
end
s1 = simul_backward_model(init, H, dseries(X, last+1, exon));
hit = max(abs(s1.AU_I_GAP(rs(1:NC)).data - target(1:NC)));
S2 = hit < 1e-10;
rep('S2 conditioned AU_I_GAP path hit in Q1..Q%d: max miss %.3e : %d\n', NC, hit, S2);
dX = X - X0; others = dX; others(1:NC, j) = 0;
S3 = max(abs(others(:))) == 0 && all(dX(NC+1:end, j) == 0);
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
