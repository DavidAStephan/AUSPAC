% nl2_a2_t0 -- ROW NL2-A2 Tier 0: what the EXACT mining capital stock would do to the NO-SHOCK projection (R0, T = 200, the record, CWD
% auspac/model). The exact PIM K = (1-delta_m)K(-1) + IB_M is run over the dbase history from the ABS 1993 anchor (data/market_sector_capital.csv
% k_mining, June 1993, $m -> the dbase IB_M units) and then along the BASE projection's own IB_M path; its de-drifted growth is set against
% the model's linear AU_DLN_KM on the same path. The cumulative difference is the log mining-capital LEVEL the exact form would remove
% (or add) relative to the linear chain -- the object that sets mining capacity (AU_QNM_CYC at kappa_qk_m) and the NLEAF_M I/K term.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nl2: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; out = fullfile(fileparts(root), 'research', 'model_build/programmes/nonlinear_scope_2026-09-26', 'nl2_a2_t0.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P = @(n) M_.params(find(strcmp(M_.param_names, n), 1));
dm = P('au_delta_k_m'); gkm = P('au_g_km'); kq = P('au_kappa_qk_m');
[initB, innov0B, exonB, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
db = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
ib = db.AU_IB_M.data; dts = db.dates;
C = readtable(fullfile(fileparts(root), 'data', 'market_sector_capital.csv'));
k93 = C.k_mining(C.year == 1993);
i93 = find(dts == dates('1993Q2'), 1);            % June 1993
scale = median(ib(isfinite(ib))) / 1;              % report only
unit = 1; if median(ib(isfinite(ib))) < 1000, unit = 1e-3; end   % dbase IB_M in $bn when its median is < 1000
K = nan(size(ib)); K(i93) = k93*unit;
for t = i93+1:numel(ib), if isfinite(ib(t)), K(t) = (1 - dm)*K(t-1) + ib(t); else, K(t) = K(t-1); end, end
il = find(dts == lastB, 1); assert(~isempty(il), 'launch date not in the dbase');
Klaunch = K(il);
fprintf(fid, 'nl2_a2_t0 | %s | model %s | units: IB_M median %.1f (%s) | ABS 1993 k_mining %.0f $m\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), ...
        strtrim(evalc('system(''git hash-object consumption_joint.mod'');')), median(ib(isfinite(ib))), ifelse(unit == 1, '$m', '$bn'), k93);
for yr = [2005 2012 2020 2025]
    q = find(dts == dates(sprintf('%dQ2', yr)), 1);
    fprintf(fid, '  history check %d: exact PIM %.1f vs ABS %.1f (%s)\n', yr, K(q), C.k_mining(C.year == yr)*unit, ifelse(unit == 1, '$m', '$bn'));
end
fprintf(fid, '  launch: K %.2f, IB_M %.3f, I/K %.4f vs BGP (delta+g) %.4f\n', Klaunch, ib(il), ib(il)/Klaunch, dm + gkm/100);
ibp = s0.AU_IB_M(rs).data; Kp = zeros(T, 1); k = Klaunch;
for t = 1:T, k = (1 - dm)*k + ibp(t); Kp(t) = k; end
dex = [log(Kp(1)/Klaunch); diff(log(Kp))] - gkm/100;       % exact de-drifted growth on the base path
dli = s0.AU_DLN_KM(rs).data;                               % the model's linear state on the same path
Q = [1 4 8 20 40 100 200];
qlab = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false);
fprintf(fid, '\n  quarter:                                  %s\n', sprintf(' %8s', qlab{:}));
fprintf(fid, '  exact de-drifted growth (x100)            %s\n', sprintf(' %+8.4f', 100*dex(Q)));
fprintf(fid, '  linear AU_DLN_KM (x100)                   %s\n', sprintf(' %+8.4f', 100*dli(Q)));
cum = cumsum(dex - dli);
fprintf(fid, '  cumulative log-level difference (x100)    %s\n', sprintf(' %+8.4f', 100*cum(Q)));
fprintf(fid, '  x kappa_qk_m %.3f = mining capacity (x100) %s\n', kq, sprintf(' %+8.4f', 100*kq*cum(Q)));
fprintf(fid, '  base mining output AU_Q_M share of GDP at launch %.4f\n', s0.AU_Q_M(rs(1)).data/s0.AU_YER(rs(1)).data);
fprintf(fid, '\nNL2 A2 T0: DONE\n'); fprintf('nl2 -> %s\n', out);
function v = ifelse(c, a, b), if c, v = a; else, v = b; end, end
