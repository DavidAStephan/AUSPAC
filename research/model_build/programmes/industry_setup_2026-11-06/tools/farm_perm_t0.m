function farm_perm_t0(tree, out)
% farm_perm_t0 -- the disclosure-52 measurement (the principal, 2026-11-07, "option 1": disclose, do not re-specify): R0 on the record, a
% SUSTAINED +1 % farm output gap (res_AU_YHAT_AG_GAP = 0.01*(1 - au_rho_ag) every quarter after a 0.01 impact, so AU_YHAT_AG_GAP sits at 0.01)
% against the no-shock path; per $ of farm VA change: GDP, the other sectors, farm exports, imports. A one-quarter arm (the sector probe's) for
% comparison. CWD is set to <tree>/auspac/model. Token 'FARM PERM T0: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); cd(fullfile(tree, 'auspac', 'model'));
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
rho = M_.params(strcmp(M_.param_names, 'au_rho_ag')); j = find(strcmp(exonB, 'res_AU_YHAT_AG_GAP')); assert(~isempty(j), 'farm_perm_t0: res_AU_YHAT_AG_GAP not exogenous');
s0 = auspac_simul_bw(initB, T, innov0B);
X = innov0B.data; X(1, j) = X(1, j) + 0.01; X(2:end, j) = X(2:end, j) + 0.01*(1 - rho);
sP = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
X1 = innov0B.data; X1(1, j) = X1(1, j) + 0.01;
sT = auspac_simul_bw(initB, T, dseries(X1, lastB+1, exonB));
V = {'AU_Q_AG', 'AU_YER', 'AU_Q_NM', 'AU_Q_NMK', 'AU_Q_M', 'AU_Q_DW', 'AU_TLS', 'AU_X_AG', 'AU_X', 'AU_M', 'AU_HH_COR', 'AU_YHAT_AG_GAP'};
fid = fopen(out, 'w'); fprintf(fid, 'arm,q,%s\n', strjoin(V, ','));
for a = {{'perm', sP}, {'temp', sT}}
    s1 = a{1}{2};
    for q = [1 2 4 8 12 20 40 80 200]
        d = cellfun(@(v) s1{v}(rs(q)).data - s0{v}(rs(q)).data, V);
        fprintf(fid, '%s,%d,%s\n', a{1}{1}, q, strjoin(arrayfun(@(x) sprintf('%.8g', x), d, 'UniformOutput', false), ','));
    end
end
fclose(fid); fprintf('FARM PERM T0: DONE (%s; rho_ag %.4f)\n', out, rho);
end
