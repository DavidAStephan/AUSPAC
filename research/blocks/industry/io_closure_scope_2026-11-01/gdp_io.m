function gdp_io(out)
R='/Users/davidstephan/Documents/AUSPAC/auspac';
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ oo_ %#ok<GVMIS,NUSED>
cd(fullfile(R,'model')); addpath(R); addpath(fullfile(R,'parity')); addpath(fullfile(R,'probes'));
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f=1e-9; options_.dynatol.x=1e-12; options_.simul.maxit=200;
T=120; [initB,innov0B,exonB,lastB]=auspac_baseline(T); rs=(lastB+1):(lastB+T);
s0=auspac_simul_bw(initB,T,innov0B);
V={'AU_YER','AU_HH_COR','AU_C_RENT_K','AU_IB_M','AU_IB_NM','AU_IH','AU_G','AU_IG','AU_X_NR','AU_X_RES','AU_X','AU_M','AU_IV_L','AU_Q_M','AU_Q_NM','AU_Q_NMK','AU_Q_DW','AU_Q_AG','AU_TLS'};
fid=fopen(out,'w'); c=onCleanup(@() fclose(fid));
fprintf(fid,'arm,q,%s\n',strjoin(V,','));
wr=@(lab,s) arrayfun(@(t) fprintf(fid,'%s,%d,%s\n',lab,t,strjoin(arrayfun(@(i) sprintf('%.8f',subsref(s{V{i}}(rs).data,struct('type','()','subs',{{t}}))),1:numel(V),'UniformOutput',false),',')),[1 4 8 12 20 40]);
wr('base',s0);
arms={{'eps_i',{'res_AU_I_GAP','res_bs_i_gap'},0.25},{'eps_c',{'res_AU_HH_COR'},0.018927839},{'eps_g',{'res_AU_G'},0.043789289}};
for a=arms
 X=innov0B.data; for e=a{1}{2}, j=find(strcmp(exonB,e{1}),1); X(1,j)=X(1,j)+a{1}{3}; end
 s1=auspac_simul_bw(initB,T,dseries(X,lastB+1,exonB)); wr(a{1}{1},s1);
end
end
