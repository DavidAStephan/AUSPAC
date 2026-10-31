function gdp_sides(out)
R='/Users/davidstephan/Documents/AUSPAC/auspac';
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ oo_ %#ok<GVMIS,NUSED>
cd(fullfile(R,'model')); addpath(R); addpath(fullfile(R,'parity')); addpath(fullfile(R,'probes'));
fid=fopen(out,'w'); c=onCleanup(@() fclose(fid)); p=@(varargin) fprintf(fid,varargin{:});
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f=1e-9; options_.dynatol.x=1e-12; options_.simul.maxit=200;
T=120; [initB,innov0B,exonB,lastB]=auspac_baseline(T); rs=(lastB+1):(lastB+T);
s0=auspac_simul_bw(initB,T,innov0B); q=[1 4 8 12 20 40];
L=@(s,v) s{v}(rs).data;
vb=M_.endo_names; has=@(v) any(strcmp(vb,v));
exoval=@(v) innov0B{v}(rs).data;
p('endogenous? AU_SD %d AU_REST_DEM %d AU_QADJ_M %d\n',has('AU_SD'),has('AU_REST_DEM'),has('AU_QADJ_M'));
ex=setdiff(exonB,{}); 
get=@(s,X,v) gv(s,X,v,rs,exonB);
p('\nBASELINE levels at Q1/Q20/Q40/Q120 ($bn):\n');
for v={'AU_YER','AU_REST_DEM','AU_C_RDEV','AU_IV_L','AU_SD','AU_TLS','AU_Q_WEDGE','AU_Q_NM','AU_SD_N','AU_YEN'}
  x=gv(s0,innov0B.data,v{1},rs,exonB); p('%-12s %s\n',v{1},sprintf(' %10.4f',x([1 20 40 120])));
end
x=gv(s0,innov0B.data,'res_AU_YER',rs,exonB); p('%-12s %s\n','res_AU_YER',sprintf(' %10.4f',x([1 20 40 120])));
arms={{'eps_i +100bp',{'res_AU_I_GAP','res_bs_i_gap'},0.25},{'eps_c',{'res_AU_HH_COR'},0.018927839}};
for a=arms
 X=innov0B.data; for e=a{1}{2}, j=find(strcmp(exonB,e{1}),1); X(1,j)=X(1,j)+a{1}{3}; end
 s1=auspac_simul_bw(initB,T,dseries(X,lastB+1,exonB));
 d=@(v) gv(s1,X,v,rs,exonB)-gv(s0,innov0B.data,v,rs,exonB);
 p('\n== %s: deviations, $bn at Q %s\n',a{1}{1},sprintf('%d ',q));
 E={'AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_X','AU_M','AU_G','AU_IG','AU_IV_L','AU_REST_DEM','res_AU_YER','AU_C_RDEV'}; sg=ones(1,12); sg(6)=-1;
 Va={'AU_Q_M','AU_Q_NM','AU_Q_NMK','AU_Q_DW','AU_Q_AG','AU_TLS','AU_SD'};
 dy=d('AU_YER'); se=zeros(T,1); sv=zeros(T,1);
 p('%-12s %s\n','GDP(dY)',sprintf(' %9.4f',dy(q)));
 for i=1:12, x=sg(i)*d(E{i}); se=se+x; p(' E %-10s %s\n',E{i},sprintf(' %9.4f',x(q))); end
 for i=1:7, x=d(Va{i}); sv=sv+x; p(' V %-10s %s\n',Va{i},sprintf(' %9.4f',x(q))); end
 p('max|dY-sumE| %.3e  max|dY-sumV| %.3e\n',max(abs(dy-se)),max(abs(dy-sv)));
 % residual market sector vs its IO demand index
 y1=log(gv(s1,X,'AU_Q_NM',rs,exonB))-log(gv(s0,innov0B.data,'AU_Q_NM',rs,exonB)); y2=d('AU_Q_NM_DEM_L');
 p('dlog Q_NM (residual)      %s\n',sprintf(' %9.4f',100*y1(q))); p('dlog Q_NM_DEM (IO index)  %s\n',sprintf(' %9.4f',100*y2(q)));
 y3=d('AU_Q_NMK_L'); y4=log(gv(s1,X,'AU_Q_NMK',rs,exonB))-log(gv(s0,innov0B.data,'AU_Q_NMK',rs,exonB)); p('dlog Q_NMK                %s\n',sprintf(' %9.4f',100*y4(q)));
 p('nominal: dYEN %s\n',sprintf(' %9.4f',subsref(d('AU_YEN'),struct('type','()','subs',{{q}}))));
 p('nominal: dGVAN %s\n',sprintf(' %9.4f',subsref(d('AU_GVAN'),struct('type','()','subs',{{q}}))));
 p('nominal: dTLS_N %s\n',sprintf(' %9.4f',subsref(d('AU_TLS_N'),struct('type','()','subs',{{q}}))));
 p('nominal: dSD_N %s\n',sprintf(' %9.4f',subsref(d('AU_SD_N'),struct('type','()','subs',{{q}}))));
 p('nominal: sdN%%GDP base/shock %s\n',sprintf(' %8.4f/%-8.4f',reshape([100*gv(s0,innov0B.data,'AU_SD_N',rs,exonB)./gv(s0,innov0B.data,'AU_YEN',rs,exonB) 100*gv(s1,X,'AU_SD_N',rs,exonB)./gv(s1,X,'AU_YEN',rs,exonB)]',[],1)));
end
p('\nGDP SIDES: DONE\n');
end
function x=gv(s,X,v,rs,exonB)
 j=find(strcmp(exonB,v),1);
 if ~isempty(j), x=X(:,j); if numel(x)<120, x(end+1:120)=0; end; x=x(1:120); else x=s{v}(rs).data; end
end
