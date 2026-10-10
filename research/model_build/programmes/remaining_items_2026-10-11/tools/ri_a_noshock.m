% ri_a_noshock -- ROW RI.A (ledger hygiene for N1.6 and N1.0b): the record's NO-SHOCK R0 path at T = 800 on the record's OWN calibration
% (auspac_baseline default 'rebase', scalars read from auspac/parity/rebase_calibration.txt, calibrated at T = 200). Measures, per the
% level-vs-drift rule, Q1 / Q20 / Q100 / Q200 / Q400 / Q600 / Q800 AND the Q200->Q800 change of every object N1.6 and N1.0b named.
% Touches no model file and writes no calibration. CWD = auspac/model; called BY NAME with this folder on the path.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'ri_a_noshock: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
here = fileparts(mfilename('fullpath')); out = fullfile(fileparts(here), 'evidence', 'ri_a', 'ri_a_noshock_report.txt');
global M_ options_ %#ok<NUSED>
T = 800;
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, ~, lastB] = auspac_baseline(T);
sim0 = auspac_simul_bw(initB, T, innov0B); rs = (lastB+1):(lastB+T);
fid = fopen(out,'w'); c = onCleanup(@() fclose(fid));
mdc = java.security.MessageDigest.getInstance('SHA-1'); fm = fopen('consumption_joint.mod','r'); mdc.update(fread(fm, Inf, '*uint8')); fclose(fm);
fprintf(fid,'ri_a_noshock | %s | consumption_joint.mod sha1 %s | R0 no-shock, res_carry=%s, T=%d\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), ...
        sprintf('%02x', typecast(mdc.digest(),'uint8')), getenv_or('AUSPAC_RES_CARRY','rebase (default)'), T);
Q = [1 20 100 200 400 600 800]; qlab = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false);
fprintf(fid,'%-18s %s %12s %12s\n','variable', sprintf('%12s', qlab{:}), 'd(Q200->800)', 'd/q 600-800');
V = {'AU_U_GAP','AU_Y_GAP','AU_H_GAP','AU_S_GAP','AU_PI_GAP','AU_I_GAP','AU_YHAT_NM_DEM','AU_YHAT_DW_GAP','AU_YHAT_NMK_DEM','AU_K_DW_USE','AU_K_DW_G','AU_NFA_GDP'};
allfin = true;
for i = 1:numel(V)
    if ~ismember(V{i}, sim0.name), fprintf(fid,'%-18s ABSENT\n', V{i}); continue, end
    x = sim0{V{i}}(rs).data; allfin = allfin && all(isfinite(x));
    fprintf(fid,'%-18s %s %+12.6f %+12.3e\n', V{i}, sprintf('%+12.6f', x(Q)), x(800)-x(200), (x(800)-x(600))/200);
end
% the realised BGP against the typed constants (N1.0b): 100*dlog of the real levels over Q600-800
L = {'AU_YER','AU_IH','AU_X'};
for i = 1:numel(L)
    if ~ismember(L{i}, sim0.name), continue, end
    x = sim0{L{i}}(rs).data; g = 100*(log(x(800))-log(x(600)))/200;
    fprintf(fid,'growth %-10s Q600-800 %+.6f %%/q\n', L{i}, g);
end
pg = {'au_g_y','au_g_ih','au_g_x','au_g_c','au_g_ib','au_g_g','au_g_m'};
for i = 1:numel(pg), fprintf(fid,'typed %-8s %.10f\n', pg{i}, M_.params(strcmp(M_.param_names, pg{i}))); end
fprintf(fid,'all finite: %d\nRI_A NOSHOCK: DONE\n', allfin);
fprintf('ri_a_noshock -> %s\n', out);
function v = getenv_or(n, d), v = getenv(n); if isempty(v), v = d; end, end
