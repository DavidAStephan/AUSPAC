function rvg_tier0(out, root)
% rvg_tier0 -- PROGRAMME RV batch G Tier 0 (PREREG_RVG.md, R373): the consumption response to a +1 pp personal income-tax (PAYG) rate rise
% (res_c_taupayg += 0.01 at Q1, the gap a FRACTION), R0, T = 200, on the tree at `root` (default the live repo): AU_TAU_PAYG_GAP and
% consumption (AU_HH_COR) and GDP (AU_YER) in % at Q1..Q12, the trough. Disclosure 39 quotes the trough ("about 0.08 % at Q3", SP.F).
% Token 'RVG TIER0: DONE'.
if nargin < 2 || isempty(root), root = '/Users/davidstephan/Documents/AUSPAC'; end
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = fullfile(root, 'auspac');
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('RVG TIER0 (R0) | %s | consumption_joint.mod %s | %s\n', root, strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
pn = cellstr(M_.param_names); p('au_c_pvtax %.10f | au_c_tw_tau %.10f\n', M_.params(strcmp(pn, 'au_c_pvtax')), M_.params(strcmp(pn, 'au_c_tw_tau')));
T = 200; [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
s0 = auspac_simul_bw(initB, T, innov0B); g0 = @(v) s0{v}(rs).data;
X = innov0B.data; j = find(strcmp(exonB, 'res_c_taupayg'), 1); assert(~isempty(j), 'rvg: res_c_taupayg not exogenous'); X(1, j) = X(1, j) + 0.01;
s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB)); g1 = @(v) s1{v}(rs).data;
tau = 100*(g1('AU_TAU_PAYG_GAP') - g0('AU_TAU_PAYG_GAP')); cc = 100*(log(g1('AU_HH_COR')) - log(g0('AU_HH_COR'))); yy = 100*(log(g1('AU_YER')) - log(g0('AU_YER')));
p('tax gap pp  Q1..Q12 %s\n', sprintf(' %+.3f', tau(1:12)));
p('consumption %% Q1..Q12 %s\n', sprintf(' %+.4f', cc(1:12)));
p('GDP %%         Q1..Q12 %s\n', sprintf(' %+.4f', yy(1:12)));
[m, i] = min(cc(1:40)); p('consumption trough %+.4f %% @Q%d\n', m, i);
p('RVG TIER0: DONE\n');
end
