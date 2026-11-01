% sdn_share_path -- ROW IOC2 (R397, register §1.-1101): the no-shock path of the nominal discrepancy SHARE, a fixed point. At it AU_VN_NM = AU_VN_NM_H on the no-shock path, so the
% closure moves no no-shock object and every shock leaves the share where it was. Writes auspac/parity/sdn_share_path.txt, read by auspac_baseline.m, guarded by Check RC.
% Run by auspac/run_unconditional.sh. CWD = auspac/model, called by name. ENV: SDN_T (default 400).
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'sdn_share_path: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 400; if ~isempty(getenv('SDN_T')), T = str2double(getenv('SDN_T')); end
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
j = find(strcmp(exonB,'AU_SDN_S'),1); assert(~isempty(j), 'sdn_share_path: AU_SDN_S is not an exogenous of this model');
X = innov0B.data; s = X(1:T,j); dmax = Inf; n = 0;
while dmax > 1e-11 && n < 12
    sim = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB)); G = @(v) sim{v}(rs).data;
    sn = 1 - (G('AU_VN_M') + G('AU_VN_NM_H') + G('AU_VN_NMK') + G('AU_VN_DW') + G('AU_VN_AG') + G('AU_TLS_N'))./G('AU_YEN');
    dmax = max(abs(sn - s)); s = sn; X(1:T,j) = s; n = n + 1; fprintf('sdn_share_path: pass %d, max change %.3e\n', n, dmax);
end
assert(dmax <= 1e-11, 'sdn_share_path: no fixed point in %d passes (%.3e)', n, dmax);
mdS = java.security.MessageDigest.getInstance('MD5'); fS = fopen(fullfile(pwd,'consumption_joint.mod'),'r'); mdS.update(fread(fS, Inf, '*uint8')); fclose(fS);
fid = fopen(fullfile(root,'parity','sdn_share_path.txt'),'w'); c = onCleanup(@() fclose(fid));
fprintf(fid,'stamp=%s\nmodel_md5=%s\nlaunch=%s\nT=%d\npasses=%d\nmax_change=%.3e\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), sprintf('%02x', typecast(mdS.digest(), 'uint8')), char(lastB), T, n, dmax);
fprintf(fid,'S=%.17g\n', s); fprintf(fid,'SDN SHARE PATH: DONE\n');
