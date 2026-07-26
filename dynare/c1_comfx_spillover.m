% c1_comfx_spillover.m -- which OTHER shocks does the COMFX wedge touch?
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph nolog
n=M_.endo_nbr; ne=M_.exo_nbr; ys=oo_.dr.ys; yy0=repmat(ys,3,1); x0=zeros(1,ne);
g1=full(au_pac.dynamic_g1(yy0,x0,M_.params,ys,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
T=-(g1(:,n+1:2*n)\g1(:,1:n)); R=-(g1(:,n+1:2*n)\g1(:,3*n+1:3*n+ne));
gi=@(v) find(strcmp(M_.endo_names,v),1); ei=@(v) find(strcmp(M_.exo_names,v),1);
rho_s=M_.params(find(strcmp(M_.param_names,'rho_s'),1));
H=200; es=ei('eps_s'); Ws=zeros(n,H); Ws(:,1)=R(:,es); for t=2:H, Ws(:,t)=T*Ws(:,t-1); end
sim=@(si,sz) simloc(T,R,si,sz,H,ne);
shocks={'eps_pcom',10.0;'eps_q_us',0.01;'eps_cn',1.0;'eps_i',0.25;'eps_g',1.0;'eps_pQ_nm',1.0};
bn=0.0395; rr=0.35;
fprintf('\n%-12s %12s %14s %14s %14s\n','shock','max|dln_pcom|','s_gap pk BASE','s_gap pk ACT','pi_au pk BASE->ACT');
for k=1:size(shocks,1)
  ix=ei(shocks{k,1}); if isempty(ix), fprintf('%-12s  (no such shock)\n',shocks{k,1}); continue; end
  Y=sim(ix,shocks{k,2}); d=Y(gi('dln_pcom'),:);
  rp=zeros(1,H); f=zeros(1,H);
  for t=1:H, rpl=(t>1)*rp(max(t-1,1)); rp(t)=rr*rpl+bn*d(t)/100; f(t)=-(rp(t)-rho_s*rpl); end
  Yw=Y; for j=1:H, if abs(f(j))>1e-15, Yw(:,j:H)=Yw(:,j:H)+f(j)*Ws(:,1:H-j+1); end, end
  a0=-100*Y(gi('s_gap'),:); a1=-100*Yw(gi('s_gap'),:);
  [p0,q0]=max(abs(a0)); [p1,q1]=max(abs(a1));
  b0=Y(gi('pi_au'),:); b1=Yw(gi('pi_au'),:);
  [r0,~]=max(abs(b0)); [r1,~]=max(abs(b1));
  fprintf('%-12s %12.3e %9.4f@q%-3d %9.4f@q%-3d %7.4f -> %7.4f\n', shocks{k,1}, max(abs(d)), ...
    a0(q0),q0, a1(q1),q1, b0(find(abs(b0)==r0,1)), b1(find(abs(b1)==r1,1)));
end
function Y=simloc(T,R,si,sz,H,ne)
  s=zeros(ne,1); s(si)=sz; nn=size(T,1); Y=zeros(nn,H); Y(:,1)=R*s; for t=2:H, Y(:,t)=T*Y(:,t-1); end
end
