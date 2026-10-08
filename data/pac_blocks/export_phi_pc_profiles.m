%% export_phi_pc_profiles.m -- emit the estimated CUMULATIVE consumer ERPT profiles + HAC
%  covariances, for the MODEL-SPACE minimum distance in archive/b4_phi_pc_mindist.m.
%
%  Four profiles: {full, 1993Q2+} x {consumer eq WITH own AR(1), consumer eq in the MODEL's own
%  form (ECM level term, no own lag)}.  The AR variant is the one MOST favourable to a Koyck
%  pipeline (it is the one that shows a slow ERPT build-up); the model-form variant is the one the
%  model can actually deliver.  Also the border profile, for reference.
%
%  Writes data/pac_blocks/phi_pc_profiles.mat

addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
proj=auspac_paths('root');
addpath(fullfile(proj,'data')); addpath(fullfile(proj,'data','pac_helpers'));
OMEGA_PC=0.2162; NL=8; HACL=8; H=12;

qk=@(d) year(d)*4+quarter(d);
nms={'A2303940R','A2303730T','A2303729J','FXRTWI_full'};
S=struct();
for i=1:numel(nms), [d,v]=get_series(nms{i}); ok=~isnan(v)&~isnat(d); S.(nms{i})=containers.Map(qk(d(ok)),v(ok)); end
kall=(1970*4+1):(2026*4+2); G=nan(numel(kall),numel(nms));
for i=1:numel(nms), m=S.(nms{i}); for t=1:numel(kall), if isKey(m,kall(t)), G(t,i)=m(kall(t)); end, end, end
pC=G(:,1); pQ=G(:,2); pM=G(:,3); twi=G(:,4);
dl=@(x) 100*[NaN; diff(log(x))];
d_pC=dl(pC); d_pQ=dl(pQ); d_pM=dl(pM); d_twi=dl(twi);
lpC=log(pC); lpQ=log(pQ); lpM=log(pM);
EC=[NaN; ((1-OMEGA_PC)*lpQ(1:end-1)+OMEGA_PC*lpM(1:end-1))-lpC(1:end-1)];
qd=datetime(floor((kall-1)/4), mod(kall-1,4)*3+1,1)';
DGST=double(qd==datetime(2000,7,1));
Zt=[]; for j=0:NL, Zt=[Zt,[nan(j,1); d_twi(1:end-j)]]; end

P=struct();
tags={'full_AR','full_MODELFORM','post93_AR','post93_MODELFORM'};
for c=1:4
   useAR = mod(c,2)==1;
   if c<=2, msk=true(numel(kall),1); else, msk=qd>=datetime(1993,4,1); end
   if useAR, X=[ones(numel(kall),1), [NaN; d_pC(1:end-1)], d_pQ, DGST, Zt];
   else,     X=[ones(numel(kall),1), EC,                  d_pQ, DGST, Zt]; end
   g=all(isfinite([d_pC,X]),2)&msk; y=d_pC(g); XX=X(g,:); N=sum(g);
   [b,~,V]=olshac_local(y,XX,HACL);
   k=size(XX,2); iG=(k-NL):k;
   if useAR, rho=b(2); iR=2; else, rho=0; iR=0; end
   cfun=@(bb) local_cum(bb,iR,iG,NL,H);
   c0=cfun(b); nb=numel(b); J=zeros(H+1,nb);
   for q=1:nb
      st=max(1e-6,1e-5*abs(b(q))); bp=b; bp(q)=bp(q)+st; bm=b; bm(q)=bm(q)-st;
      J(:,q)=(cfun(bp)-cfun(bm))/(2*st);
   end
   P.(tags{c}) = struct('c',c0,'V',J*V*J','N',N,'rho',rho);
   fprintf('%-16s N=%3d rho=%+0.3f  cum: %s\n', tags{c}, N, rho, sprintf('%+0.4f ', c0));
end
save(fullfile(proj,'data','pac_blocks','phi_pc_profiles.mat'),'-struct','P');
fprintf('wrote data/pac_blocks/phi_pc_profiles.mat\n');

function c=local_cum(b,iR,iG,NL,H)
   g=b(iG); if iR>0, r=b(iR); else, r=0; end
   t=zeros(H+1,1);
   for h=0:H
      s=0; for j=0:min(h,NL), s=s+g(j+1)*r^(h-j); end
      t(h+1)=s;
   end
   c=-cumsum(t);
end
function [b,se,V]=olshac_local(y,X,L)
   b=X\y; e=y-X*b; XtX=X'*X; S=(X.*e)'*(X.*e);
   for l=1:L, w=1-l/(L+1); G=(X(1+l:end,:).*e(1+l:end))'*(X(1:end-l,:).*e(1:end-l)); S=S+w*(G+G'); end
   V=(XtX\S)/XtX; se=sqrt(diag(V));
end
