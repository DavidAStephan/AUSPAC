% ca_account_probe -- ROW CO8.E5 (programme CO, research/model_build/programmes/close_out_2026-11-13/specs/CO8_SPEC.md): the R0 paths the external-account
% identity reads. Writes auspac/probes/ca_account_dump.csv; Check CA (auspac/aux/check_ca_account.py) does the accounting, so a guard sweep runs no MATLAB.
% CWD = auspac/model, called by name after io_account_probe (auspac/run_sector_probe.sh). Same layout as io_account_dump.csv: md5 header, 'arm,q,<columns>', DONE footer.
% No-shock path plus six arms: the class-table impulses (eps_i, eps_c, eps_s, eps_pibar_au; amplitudes as io_account_probe.m), the permanent commodity-price
% step (eps_tot_perm: res_AU_PCOM_BAR + res_AU_PCOM_STEP, log 1.1, as lr_probe.m) and the world bulk wedge (eps_pbulk: AU_PBULK_W +0.10 level, as extra_arms_probe.m).
% ENV: CA_T (default 200).
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'ca_account_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
Tca = 200; if ~isempty(getenv('CA_T')), Tca = str2double(getenv('CA_T')); end
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(Tca);
options_.dynatol.f = 1e-11;   % 2026-11-30 (register 1.-1222): the backward solver's residual stop for THIS probe's simulations, TIGHTER than the 1e-9 auspac_baseline sets (which overrides the line above). At batch MC one quarter (Q148, eps_pibar_au) stopped with 6.8e-08 of GDP left on the trade-balance identity, over Check CA's S2 wall 1e-8: the solver's stop, not the bookkeeping (every other quarter and arm at 1e-14)
rs = (lastB+1):(lastB+Tca); sim0 = auspac_simul_bw(initB, Tca, innov0B);
% ROW C2 (register §1.-1179): the owners are paid net of mining depreciation, so Check CA also reads the business-investment price legs and the mining
% capital stock one quarter earlier (AU_KM_L_LAG: q=1 carries the launch stock, which no arm moves).
Vca = {'AU_NFA_GDP','AU_TB_EFF','AU_TBN_GDP','AU_EN_X','AU_EN_M','AU_YEN','AU_INC_OUT_GAP','AU_OWN_GAP','AU_OWN_N','AU_GOS_M','AU_VN_M','AU_REV_RES_GAP','AU_GOS_DIST','AU_S_GAP','AU_S_BAR','AU_CA_GAP','AU_B_ROW','AU_P_IB_L','AU_P_STAR_L'};
Xca = {'res_AU_NFA_GDP','res_AU_INC_OUT_GAP','X_AU_TBNREF','X_AU_OWNREF','AU_PADJ_IB'};
% ROW CT (register §1.-1181): once the company-tax reference is compiled, the owners pay their share of a change in company tax; the dump then carries the
% tax gap, its reference and a seventh arm, a company-tax impulse (the only arm on which that term moves).
hasCT = any(strcmp(exonB, 'X_AU_CITREF')); if hasCT, Vca{end+1} = 'AU_TAU_CIT_GAP'; Xca{end+1} = 'X_AU_CITREF'; end
mdCA = java.security.MessageDigest.getInstance('MD5'); fCA = fopen(fullfile(pwd,'consumption_joint.mod'),'r'); mdCA.update(fread(fCA, Inf, '*uint8')); fclose(fCA);
fileCA = fullfile(root,'probes','ca_account_dump.csv'); fidCA = fopen(fileCA,'w'); cCA = onCleanup(@() fclose(fidCA));
fprintf(fidCA,'# ca_account_probe | %s | T=%d | model_md5=%s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), Tca, sprintf('%02x', typecast(mdCA.digest(), 'uint8')));
fprintf(fidCA,'arm,q,%s,%s,AU_KM_L_LAG\n', strjoin(Vca,','), strjoin(Xca,','));
%        arm            exogenous names                          size         impulse (1) or level (0)
Aca = {'base',{},0,1; 'eps_i',{'res_AU_I_GAP','res_bs_i_gap'},0.25,1; 'eps_c',{'res_AU_HH_COR'},0.018927839,1; 'eps_s',{'res_AU_S_GAP','res_bs_s_gap'},-9.9057861,1; ...
       'eps_pibar_au',{'res_AU_PIBAR'},0.25,1; 'eps_tot_perm',{'res_AU_PCOM_BAR','res_AU_PCOM_STEP'},log(1.10),1; 'eps_pbulk',{'AU_PBULK_W'},0.10,0};
if hasCT, Aca(end+1,:) = {'eps_cit',{'res_fisc_taucit'},0.01,1}; end
for a = 1:size(Aca,1)
    X = innov0B.data;
    for e = Aca{a,2}, j = find(strcmp(exonB,e{1}),1); assert(~isempty(j),'ca_account_probe: %s is not exogenous',e{1}); if Aca{a,4}, X(1,j) = X(1,j) + Aca{a,3}; else, X(:,j) = X(:,j) + Aca{a,3}; end, end
    if a == 1, s = sim0; else, s = auspac_simul_bw(initB, Tca, dseries(X, lastB+1, exonB)); end
    Dca = zeros(Tca, numel(Vca)+numel(Xca)+1);
    for i = 1:numel(Vca), Dca(:,i) = s{Vca{i}}(rs).data; end
    for i = 1:numel(Xca), j = find(strcmp(exonB,Xca{i}),1); assert(~isempty(j),'ca_account_probe: %s is not exogenous',Xca{i}); Dca(:,numel(Vca)+i) = X(1:Tca,j); end
    kl = s{'AU_KM_L'}(rs-1).data; assert(numel(kl) == Tca, 'ca_account_probe: the lagged mining stock has %d rows', numel(kl)); Dca(:,end) = kl;
    for t = 1:Tca, fprintf(fidCA,'%s,%d,%s\n', Aca{a,1}, t, strjoin(arrayfun(@(v) sprintf('%.17g',v), Dca(t,:), 'UniformOutput', false), ',')); end
end
fprintf(fidCA,'# CA ACCOUNT PROBE: DONE\n');
disp('CA_ACCOUNT_PROBE: DONE');
