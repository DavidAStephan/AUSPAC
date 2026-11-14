% io_account_probe -- ROW IOC1 (R397, register §1.-1101): the R0 paths the exact market account reads. Writes auspac/probes/io_account_dump.csv; Check IOA
% (auspac/aux/check_io_account.py) does the accounting, so a guard sweep runs no MATLAB. CWD = auspac/model, called by name after sector_layer_probe.
% No-shock path plus seven class arms, one quarter's impulse except world demand (a level). ENV: IOA_T (default 80).
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'io_account_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 80; if ~isempty(getenv('IOA_T')), T = str2double(getenv('IOA_T')); end
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
rs = (lastB+1):(lastB+T); sim0 = auspac_simul_bw(initB, T, innov0B);
V = {'AU_YER','AU_HH_COR','AU_C_RENT_K','AU_IB_M','AU_IB_NM','AU_IB','AU_IH','AU_G','AU_IG','AU_X_NR','AU_X_RES','AU_X_AG','AU_M','AU_IV_L','AU_BUF_M','AU_Q_M','AU_Q_NM','AU_Q_NMK','AU_Q_DW','AU_Q_AG','AU_TLS','AU_IAD_L','AU_YHAT_DW_GAP','AU_C_RDEV','AU_SD_N','AU_YEN','AU_MARGIN_NM','AU_IV_AGS','AU_S_AGS'};   % ROW CO7: the in-transit farm stock (Check IOA IVS term, S6)
X0 = {'AU_REST_DEM','res_AU_YER','AU_SD','AU_IV_FARM'};   % ROW FS3 (R414, register §1.-1136): + AU_X_AG / AU_IV_FARM
mdS = java.security.MessageDigest.getInstance('MD5'); fS = fopen(fullfile(pwd,'consumption_joint.mod'),'r'); mdS.update(fread(fS, Inf, '*uint8')); fclose(fS);
f = fullfile(root,'probes','io_account_dump.csv'); fid = fopen(f,'w'); c = onCleanup(@() fclose(fid));
fprintf(fid,'# io_account_probe | %s | T=%d | model_md5=%s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), T, sprintf('%02x', typecast(mdS.digest(), 'uint8')));
fprintf(fid,'arm,q,%s,%s\n', strjoin(V,','), strjoin(X0,','));
A = {'base',{},0,1; 'eps_i',{'res_AU_I_GAP','res_bs_i_gap'},0.25,1; 'eps_c',{'res_AU_HH_COR'},0.018927839,1; 'eps_g',{'res_AU_G'},0.043789289,1; 'eps_s',{'res_AU_S_GAP','res_bs_s_gap'},-9.9057861,1; 'eps_pibar',{'res_AU_PIBAR'},0.25,1; 'eps_wdr',{'AU_WDR_L'},0.01,0; 'eps_tot',{'res_AU_PCOM_BAR'},0.1,1};
for a = 1:size(A,1)
    X = innov0B.data;
    for e = A{a,2}, j = find(strcmp(exonB,e{1}),1); assert(~isempty(j),'io_account_probe: %s is not exogenous',e{1}); if A{a,4}, X(1,j) = X(1,j) + A{a,3}; else, X(:,j) = X(:,j) + A{a,3}; end, end
    if a == 1, s = sim0; else, s = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB)); end
    D = zeros(T, numel(V)+numel(X0));
    for i = 1:numel(V), D(:,i) = s{V{i}}(rs).data; end
    for i = 1:numel(X0), j = find(strcmp(exonB,X0{i}),1); assert(~isempty(j),'io_account_probe: %s is not exogenous',X0{i}); D(:,numel(V)+i) = X(1:T,j); end
    if a == 1   % ROW AF1.a: quarter 0 of the base arm = the LAUNCH quarter the simulation starts from (the last history observation, in the initial condition); Check IOA S6 evaluates the build's au_ags_cx on it. The exogenous columns are not defined there (NaN).
        D0 = nan(1, numel(V)+numel(X0)); for i = 1:numel(V), D0(i) = s{V{i}}(lastB).data; end
        fprintf(fid,'%s,0,%s\n', A{a,1}, strjoin(arrayfun(@(v) sprintf('%.17g',v), D0, 'UniformOutput', false), ','));
    end
    for t = 1:T, fprintf(fid,'%s,%d,%s\n', A{a,1}, t, strjoin(arrayfun(@(v) sprintf('%.17g',v), D(t,:), 'UniformOutput', false), ',')); end
end
fprintf(fid,'# IO ACCOUNT PROBE: DONE\n');
