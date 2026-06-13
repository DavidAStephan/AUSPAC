% diag_wealth_channel.m -- Phase B1 channel-signature check (REGIME=0 backward).
% Shows: (1) a house-price boom eps_ph raises wealth_gap -> consumption -> output (the
% NEW positive wealth->consumption transmission), and (2) the monetary eps_i consumption
% response is now deeper. Built from the linearised backward transition (gen_var_irfs idiom).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n = M_.endo_nbr; ne = M_.exo_nbr; ss = zeros(n,1);
yy0 = repmat(ss,3,1);
g1 = full(au_pac.dynamic_g1(yy0, zeros(1,ne), M_.params, ss, ...
      M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo); stdv=sqrt(diag(M_.Sigma_e));
H=200; row=@(v) find(strcmp(M_.endo_names,v),1);
irf=@(shk) deal_irf(T,R,stdv,M_.exo_names,shk,n,H);

vars={'wealth_gap','ph_gap','dln_c','ln_C','yhat_au','pi_au'};
fprintf('\n===== eps_ph (1-std house-price boom) =====\n');
Yp=irf('eps_ph');
for k=1:numel(vars), v=Yp(row(vars{k}),:)*100; [pk,q]=max(abs(v));
  fprintf('  %-11s peak %+9.4f%% @Q%-3d (impact %+8.4f, end %+8.4f)\n', vars{k}, v(q), q, v(1), v(end)); end

fprintf('\n===== eps_i (100bp tightening) -- consumption leg =====\n');
sc=0.25/stdv(strcmp(M_.exo_names,'eps_i')); Yi=irf('eps_i')*sc;
for k=1:numel(vars), v=Yi(row(vars{k}),:)*100; [pk,q]=max(abs(v));
  fprintf('  %-11s peak %+9.4f%% @Q%-3d (impact %+8.4f, end %+8.4f)\n', vars{k}, v(q), q, v(1), v(end)); end

function Y=deal_irf(T,R,stdv,exo,shk,n,H)
  j=find(strcmp(exo,shk),1); Y=zeros(n,H); Y(:,1)=R(:,j)*stdv(j);
  for t=2:H, Y(:,t)=T*Y(:,t-1); end
end
