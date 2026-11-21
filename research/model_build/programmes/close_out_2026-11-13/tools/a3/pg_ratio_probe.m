% pg_ratio_probe -- ROW PG (2026-11-21): disclosure line 5 said the Baumol government deflator made "debt and NFA ratios drift over long horizons".
% With the law on the efficient wage, do the nominal ratios still drift on the no-shock path? R0, T = PGR_T (default 400): the level at a grid
% of quarters, and the change a quarter over the last 100, of the net-foreign-asset ratio, the public debt residual, the discrepancy share, the
% public shares of nominal GDP, the nominal trade balance share, and annual growth of the GDP deflator. A read: no wall, no verdict.
% CWD = auspac/model. ENV: PGR_OUT, PGR_T.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'pg_ratio_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 400; if ~isempty(getenv('PGR_T')), T = str2double(getenv('PGR_T')); end
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
sim = auspac_simul_bw(initB, T, innov0B);
fid = fopen(getenv('PGR_OUT'), 'w'); c = onCleanup(@() fclose(fid));
G = @(v) pgr_get(sim, innov0B, exonB, rs, v, T);
fprintf(fid, 'PG RATIO PROBE | R0 no-shock path | T=%d | launch %s | stamp %s\n', T, char(lastB), char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
grid = unique([1 20 40 100 200 300 T-100 T]); yen = G('AU_YEN');
rows = {'AU_NFA_GDP', G('AU_NFA_GDP'); 'AU_GOV_DEBT_RES', G('AU_GOV_DEBT_RES'); 'AU_SDN_S', G('AU_SDN_S'); ...
        'AU_EN_G / AU_YEN', G('AU_EN_G')./yen; 'AU_EN_IG / AU_YEN', G('AU_EN_IG')./yen; 'AU_VN_NMK / AU_YEN', G('AU_VN_NMK')./yen; ...
        '(AU_EN_X - AU_EN_M) / AU_YEN', (G('AU_EN_X') - G('AU_EN_M'))./yen; 'AU_EN_C / AU_YEN', G('AU_EN_C')./yen};
fprintf(fid, '%-30s', 'object'); gl = compose('Q%d', grid); fprintf(fid, ' %10s', gl{:}); fprintf(fid, ' %13s\n', 'd/q last100');
for k = 1:size(rows,1)
    x = rows{k,2}; fprintf(fid, '%-30s', rows{k,1}); fprintf(fid, ' %10.5f', x(grid)); fprintf(fid, ' %+13.7f\n', (x(T) - x(T-100))/100);
end
pd = log(yen) - log(G('AU_YER'));
fprintf(fid, 'GDP deflator growth, per cent a year: Q1-Q40 %+.4f | Q40-Q100 %+.4f | Q100-Q200 %+.4f | Q%d-Q%d %+.4f\n', ...
    100*4*(pd(40) - pd(1))/39, 100*4*(pd(100) - pd(40))/60, 100*4*(pd(200) - pd(100))/100, T-100, T, 100*4*(pd(T) - pd(T-100))/100);
fprintf(fid, 'PG RATIO PROBE: DONE\n'); fprintf('PG RATIO PROBE: DONE\n');

function x = pgr_get(sim, innov, exon, rs, v, T)
% a no-shock path by name: an endogenous object from the simulation, an exogenous one from the launch innovations
if any(strcmp(sim.name, v)), x = sim{v}(rs).data; else, assert(any(strcmp(exon, v)), 'pg_ratio_probe: %s is neither endogenous nor exogenous', v); x = innov{v}.data(1:T); end
end
