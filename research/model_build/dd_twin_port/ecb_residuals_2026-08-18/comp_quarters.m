% comp_quarters.m -- component trough quarters per regime for tab_s11 (1.-61 vintage).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
fid=fopen('/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_residuals_2026-08-18/comp_quarters.txt','w');
pp=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
H=60;
for reg=[2 1]
    eval(sprintf('dynare au_pac.mod -DREGIME=%d nograph nolog noclearall fast',reg));
    s=0.25/sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'),strcmp(M_.exo_names,'eps_i')));
    pp('== R%d ==',reg);
    for v={'ln_C','ln_IB','ln_IH','ln_N'}
        y=100*s*oo_.irfs.([v{1} '_eps_i'])(1:H); [m,q]=min(y); pp('%s %+.4f @Q%d',v{1},m,q);
    end
    y=4*s*oo_.irfs.i_10y_eps_i(1:H); [m,q]=max(y); pp('i_10y %+.4f @Q%d',m,q);
end
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
T=-(g1(:,n+1:2*n)\g1(:,1:n)); R=-(g1(:,n+1:2*n)\g1(:,3*n+1:3*n+ne));
r=@(v)find(strcmp(M_.endo_names,v),1); c=find(strcmp(M_.exo_names,'eps_i'),1);
X=zeros(n,H); X(:,1)=R(:,c)*0.25; for h=2:H, X(:,h)=T*X(:,h-1); end
pp('== R0 ==');
for v={'ln_C','ln_IB','ln_IH','ln_N'}
    y=100*X(r(v{1}),:); [m,q]=min(y); pp('%s %+.4f @Q%d',v{1},m,q);
end
y=4*X(r('i_10y'),:); [m,q]=max(y); pp('i_10y %+.4f @Q%d',m,q);
fclose(fid);
