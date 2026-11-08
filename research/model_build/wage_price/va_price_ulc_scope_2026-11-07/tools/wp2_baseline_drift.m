function wp2_baseline_drift(ws)
% wp2_baseline_drift -- WP2 diagnosis (R423): on the dev workspace joint (variant 2 patched in), the R0 no-shock path's price-target growth,
% wage growth net of trend productivity, VA and CPI inflation over 200 quarters: how fast does the new target's drift reach the inflation target?
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); cd(fullfile(ws, 'auspac', 'model')); root = fileparts(pwd);
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes')); global M_ options_ %#ok<NUSED>
T = 200; dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[init, innov0, ~, last] = auspac_baseline(T); s = auspac_simul_bw(init, T, innov0); rs = (last+1):(last+T);
g = @(v) s.(v)(rs).data; pis = M_.params(strcmp(M_.param_names, 'au_piss_au'));
dO = 100*[NaN; diff(g('AU_PQ_O'))]; dW = 100*[NaN; diff(log(g('AU_W')))] - 100*[NaN; diff(g('AU_PROD_LAB'))]; dP = 100*[NaN; diff(log(g('AU_PQ_NM')))];
pic = g('AU_PI_AU'); pib = g('AU_PIBAR'); ug = g('AU_U_GAP'); pl = g('AU_PROD_LAB');
fprintf('BASELINE DRIFT (R0, %%/q; the inflation target %.3f): q | target growth | wage growth - trend prod growth | VA inflation | CPI | PIBAR | u gap | prod growth\n', pis);
for q = [2 4 8 13 20 25 38 50 63 75 100 150 200]
    fprintf('  Q%-3d %+.4f %+.4f %+.4f %+.4f %+.4f %+.4f %+.4f\n', q, dO(q), dW(q), dP(q), pic(q), pib(q), ug(q), 100*(pl(q) - pl(q-1)));
end
fprintf('BASELINE DRIFT: DONE\n');
end
