% m7_lobe_check.m -- M7: does FIX-A re-open the FX-CPI loop failure mode alpha_s_pi=0.01 was
% chosen to avoid? (au_pac.mod:1402: "at 0.05 the depreciation lobe pushed peak |pi_au| POSITIVE").
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph nolog
n=M_.endo_nbr; ne=M_.exo_nbr; H=200;
gi=@(v) find(strcmp(M_.endo_names,v),1); ei=@(v) find(strcmp(M_.exo_names,v),1);
base=M_.params; ia=find(strcmp(M_.param_names,'alpha_s_nfa'),1);
cf=[0.002 0.00045 0.0]; lb={'BASE 0.002','FIX-A 0.00045','a=0'};
fprintf('\n=== eps_i 100bp, REGIME=0: pi_au / pi_c / piQ NEGATIVE vs POSITIVE lobes ===\n');
fprintf('%-16s %12s %12s %12s %12s %12s %12s %10s\n','config','pi_au_min@q','pi_au_max@q','pi_c_min','pi_c_max','piQ_min','piQ_max','sgn_ok');
for k=1:3
  M_.params=base; M_.params(ia)=cf(k);
  ys=oo_.dr.ys; yy0=repmat(ys,3,1); x0=zeros(1,ne);
  g1=full(au_pac.dynamic_g1(yy0,x0,M_.params,ys,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
  T=-(g1(:,n+1:2*n)\g1(:,1:n)); R=-(g1(:,n+1:2*n)\g1(:,3*n+1:3*n+ne));
  s=zeros(ne,1); s(ei('eps_i'))=0.25; Y=zeros(n,H); Y(:,1)=R*s; for t=2:H, Y(:,t)=T*Y(:,t-1); end
  pa=Y(gi('pi_au'),:); pc=Y(gi('pi_c'),:); pq=Y(gi('piQ'),:);
  [mn,qn]=min(pa); [mx,qx]=max(pa);
  fprintf('%-16s %8.4f@%-3d %8.4f@%-3d %12.4f %12.4f %12.4f %12.4f %10d\n',lb{k},mn,qn,mx,qx,min(pc),max(pc),min(pq),max(pq),abs(mn)>abs(mx));
end
