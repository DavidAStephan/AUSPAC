function gdp_io2(out)
R='/Users/davidstephan/Documents/AUSPAC/auspac';
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ oo_ %#ok<GVMIS,NUSED>
cd(fullfile(R,'model')); addpath(R); addpath(fullfile(R,'parity')); addpath(fullfile(R,'probes'));
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f=1e-9; options_.dynatol.x=1e-12; options_.simul.maxit=200;
T=80; [initB,innov0B,exonB,lastB]=auspac_baseline(T); rs=(lastB+1):(lastB+T);
s0=auspac_simul_bw(initB,T,innov0B);
V={'AU_YER','AU_HH_COR','AU_C_RENT_K','AU_IB_M','AU_IB_NM','AU_IH','AU_G','AU_IG','AU_X_NR','AU_X_RES','AU_X','AU_M','AU_IV_L','AU_BUF_M','AU_Q_M','AU_Q_NM','AU_Q_NMK','AU_Q_DW','AU_Q_AG','AU_TLS','AU_IAD_L','AU_M_O','AU_YEN','AU_GVAN','AU_TLS_N','AU_SD_N','AU_YHAT_NM_DEM','AU_Y_GAP','AU_PGDP','AU_PGVA','AU_Q_NM_DEM_L','AU_YHAT_NMK_DEM'};
fid=fopen(out,'w'); c=onCleanup(@() fclose(fid));
fprintf(fid,'arm,q,%s\n',strjoin(V,','));
    function wr(lab,s)
      M=zeros(T,numel(V)); for i=1:numel(V), M(:,i)=s{V{i}}(rs).data; end
      for t=1:T, fprintf(fid,'%s,%d,%s\n',lab,t,sprintf('%.9g,',M(t,:))); end
    end
wr('base',s0);
arms={{'eps_i',{'res_AU_I_GAP','res_bs_i_gap'},0.25,1},{'eps_c',{'res_AU_HH_COR'},0.018927839,1},{'eps_g',{'res_AU_G'},0.043789289,1},{'eps_s',{'res_AU_S_GAP','res_bs_s_gap'},-9.9057861,1},{'eps_pibar',{'res_AU_PIBAR'},0.25,1},{'eps_wdr',{'AU_WDR_L'},0.01,0},{'eps_tot',{'res_AU_PCOM_BAR'},0.1,1}};
for a=arms
 X=innov0B.data; for e=a{1}{2}, j=find(strcmp(exonB,e{1}),1); if a{1}{4}, X(1,j)=X(1,j)+a{1}{3}; else, X(:,j)=X(:,j)+a{1}{3}; end, end
 s1=auspac_simul_bw(initB,T,dseries(X,lastB+1,exonB)); wr(a{1}{1},s1);
end
end
