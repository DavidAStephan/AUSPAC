% Third metric: DC gain (cumulative multiplier) sum(yhat_au)/sum(i_gap) -- the LIVE
% counterpart of a sustained-rate-gap long-run transmission, computed off the exact R0 T,R.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
ix=find(strcmp(M_.param_names,'sigma_q'),1);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
H=2000; ci=col('eps_i'); ry=row('yhat_au'); ri=row('i_gap'); rn=row('yhat_nm');
fprintf('%12s %14s %14s %14s\n','sigma_q','DC yhat_au','DC yhat_nm','belief LR/0.25');
for s=[0.0042 0.0059 0.00799017 0.0090 0.0120 0.0200]
 M_.params(ix)=s;
 g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss, ...
   M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
 Jm1=g1(:,1:n);J0=g1(:,n+1:2*n);Jexo=g1(:,3*n+1:3*n+ne);
 T=-(J0\Jm1);R=-(J0\Jexo);
 x=0.25*R(:,ci); sy=x(ry); si=x(ri); sn=x(rn);
 for h=2:H, x=T*x; sy=sy+x(ry); si=si+x(ri); sn=sn+x(rn); end
 fprintf('%12.6f cum_y=%12.4e cum_i=%12.6f DC=%12.6e\n', s, 100*sy, si, 100*sy/si);
end
