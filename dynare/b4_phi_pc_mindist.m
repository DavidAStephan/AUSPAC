% b4_phi_pc_mindist.m -- session 2026-07-29, B: MODEL-SPACE minimum distance for phi_pc.
%
% Task-3 route: instead of inverting ONE moment (the impact ERPT), match the MODEL's own
% cumulative consumer ERPT profile -- computed inside the model, so it carries the ECM leg, the
% domestic-price feedback and all GE -- to the data's estimated cumulative profile at MANY
% horizons simultaneously, with the profile's HAC covariance as the weight.
%
% ONE Dynare build (au_pac_b2erpt.mod, -DREGIME=0 -DERPTLAG=1, COMFX inert), then the exact
% backward state space (T,R) is rebuilt per phi_pc -- machine precision, no re-compile.
% au_pac.mod is NOT edited.  dynare/au_pac/ is NOT touched (this builds au_pac_b2erpt only).
%
% Writes dynare/b4_phi_pc_mindist.txt.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
setenv('DYN_FLAGS','');

dynare au_pac_b2erpt.mod -DREGIME=0 -DCOMFX=1 -DERPTLAG=1 nograph nolog noclearall

fid=fopen('b4_phi_pc_mindist.txt','w');
pp=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
E=@(nm) find(strcmp(M_.endo_names,nm),1);
Pn=@(nm) find(strcmp(M_.param_names,nm),1);
iphi=Pn('phi_pc'); ib=Pn('beta_s_news');
iep=find(strcmp(M_.exo_names,'eps_e_perm'),1);
M_.params(ib)=0.0;   % COMFX inert, comparable to the committed pins

ev=oo_.dr.eigval; pp('=== b4_phi_pc_mindist  %s ===', datestr(now,31));
pp('build: au_pac_b2erpt -DREGIME=0 -DERPTLAG=1  max|eig|=%.6f  n_exp=%d nfwd=%d', ...
   max(abs(ev)), sum(abs(ev)>1+1e-9), M_.nfwrd);

H=12; PHG=0:0.01:0.97; NP=numel(PHG);
PROF=zeros(NP,H+1);
for i=1:NP
   M_.params(iphi)=PHG(i);
   g1=full(au_pac_b2erpt.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
   T=-(g1(:,n+1:2*n)\g1(:,1:n)); R=-(g1(:,n+1:2*n)\g1(:,3*n+1:3*n+ne));
   HH=205; x=zeros(n,HH+1); x(:,2)=R(:,iep)*1.0;
   for h=3:HH+1, x(:,h)=T*x(:,h-1); end
   cum=cumsum(x(E('pi_au'),2:end)); fx=x(E('e_level'),201);
   PROF(i,:)=cum(1:H+1)/fx;
end
% self-assert: phi=0 must reproduce the committed profile (2026-07-28 sec 3.2)
COMM=[0.1016 0.1564 0.1816];
assert(max(abs(PROF(1,[1 2 3])-COMM))<5e-4, 'phi=0 does not reproduce the committed CPI ERPT profile');
pp('SELF-ASSERT OK: phi=0 reproduces committed CPI ERPT Q1/Q2/Q3 = %.4f %.4f %.4f', PROF(1,1),PROF(1,2),PROF(1,3));
pp('model cumulative CPI ERPT, h=0..%d:', H);
for i=[1 26 51 76 91 98]
   if i<=NP, pp('  phi=%.2f : %s', PHG(i), sprintf('%+0.4f ', PROF(i,:))); end
end
pp('');

D=load('/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/phi_pc_profiles.mat');
tags=fieldnames(D);
HS=[0 1 2 3 4 6 8 12];
pp('MINIMUM DISTANCE over h = %s   (Omega eigenvalue-floored at 1e-3*max eig)', mat2str(HS));
for t=1:numel(tags)
   S=D.(tags{t}); cD=S.c(HS+1); VD=S.V(HS+1,HS+1);
   [U,Ee]=eig((VD+VD')/2); e=real(diag(Ee)); e=max(e,1e-3*max(e)); VDr=real(U*diag(e)*U');
   W=inv(VDr);
   Jv=nan(NP,1);
   for i=1:NP
      r=cD(:)-PROF(i,HS+1)'; Jv(i)=r'*W*r;
   end
   [Jm,ix]=min(Jv); ph=PHG(ix);
   inset=PHG(Jv<=Jm+3.84);        % 95% criterion-inversion set for a scalar parameter
   df=numel(HS)-1;
   pp('  [%-16s N=%3d] PHI_hat = %.2f | J = %.2f on %d df (p=%.4f)', ...
      tags{t}, S.N, ph, Jm, df, 1-gammainc(max(Jm,0)/2, df/2));
   if isempty(inset)
      pp('       95%% criterion set: EMPTY (model rejected at every phi)');
   else
      pp('       95%% criterion set: [%.2f, %.2f]  width %.2f%s', min(inset), max(inset), ...
         max(inset)-min(inset), local_tag(min(inset),max(inset),PHG));
   end
   pp('       J(phi=0) = %.2f ; J(0.50) = %.2f ; J(0.75) = %.2f ; J(0.90) = %.2f', ...
      Jv(1), Jv(PHG==0.50), Jv(PHG==0.75), Jv(PHG==0.90));
end
pp('');
pp('DONE %s', datestr(now,31));
fclose(fid);

function s=local_tag(lo,hi,PHG)
   s='';
   if lo<=PHG(1)+1e-9 && hi>=PHG(end)-1e-9, s=' == THE WHOLE ADMISSIBLE RANGE'; end
end
