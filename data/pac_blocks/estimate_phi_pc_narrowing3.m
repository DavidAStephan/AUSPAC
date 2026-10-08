%% estimate_phi_pc_narrowing3.m -- session 2026-07-29, B, PASS 3: the DISCRIMINATING test.
%
% Passes 1-2 showed phi_pc and CONSUMER-INFLATION PERSISTENCE are observationally near-equivalent
% on ERPT evidence: adding an own lag to the consumer equation drives phi_hat from 0.765 to 0.000.
% The proposed remedy (a Koyck pipeline on the IMPORT-COST leg only) and the alternative diagnosis
% (pi_c is intrinsically sluggish) are NOT the same model and imply different fixes.
%
% They ARE separated by one moment the ERPT profile does not use: the DOMESTIC-cost leg.
%   - Koyck import pipeline  => only the IMPORT leg is lagged; the DOMESTIC leg (d p_Q) stays
%                               contemporaneous, exactly as pi_c has it now.
%   - pi_c persistence       => BOTH legs are lagged, by the same geometric decay.
% So: estimate the consumer equation with FREE distributed lags on BOTH d p_M and d p_Q and compare
% the two impact shares.  This is the test that tells a future session WHICH parameter to add.
%
% NOTHING LANDS.

addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
proj=auspac_paths('root');
addpath(fullfile(proj,'data')); addpath(fullfile(proj,'data','pac_helpers'));
OMEGA_PC=0.2162; HACL=8; LM=8; LQ=8;

qk=@(d) year(d)*4+quarter(d);
nms={'A2303940R','A2303730T','A2303729J'};
S=struct();
for i=1:numel(nms), [d,v]=get_series(nms{i}); ok=~isnan(v)&~isnat(d); S.(nms{i})=containers.Map(qk(d(ok)),v(ok)); end
kall=(1970*4+1):(2026*4+2); G=nan(numel(kall),numel(nms));
for i=1:numel(nms), m=S.(nms{i}); for t=1:numel(kall), if isKey(m,kall(t)), G(t,i)=m(kall(t)); end, end, end
pC=G(:,1); pQ=G(:,2); pM=G(:,3);
dl=@(x) 100*[NaN; diff(log(x))];
d_pC=dl(pC); d_pQ=dl(pQ); d_pM=dl(pM);
lpC=log(pC); lpQ=log(pQ); lpM=log(pM);
EC=[NaN; ((1-OMEGA_PC)*lpQ(1:end-1)+OMEGA_PC*lpM(1:end-1))-lpC(1:end-1)];
qd=datetime(floor((kall-1)/4), mod(kall-1,4)*3+1,1)';
DGST=double(qd==datetime(2000,7,1));

LM_=nan(numel(kall),LM+1); for k=0:LM, LM_(:,k+1)=[nan(k,1); d_pM(1:end-k)]; end
LQ_=nan(numel(kall),LQ+1); for k=0:LQ, LQ_(:,k+1)=[nan(k,1); d_pQ(1:end-k)]; end

fid=fopen(fullfile(proj,'data','pac_blocks','results_phi_pc_narrowing3.txt'),'w');
pp=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));
pp('=============================================================================');
pp('estimate_phi_pc_narrowing3.m  run %s   DISCRIMINATING TEST', datestr(now,31));
pp('  H_pipeline   : only the IMPORT leg is lagged (the proposed phi_pc remedy)');
pp('  H_persistence: BOTH legs are lagged (pi_c is intrinsically sluggish; no phi_pc)');
pp('=============================================================================');
pp('');
for ss=1:2
   if ss==1, msk=true(numel(kall),1); lab='full   '; else, msk=qd>=datetime(1993,4,1); lab='1993Q2+'; end
   X=[ones(numel(kall),1), EC, DGST, LM_, LQ_];
   g=all(isfinite([d_pC,X]),2)&msk; y=d_pC(g); XX=X(g,:); N=sum(g);
   [b,se,V]=olshac_local(y,XX,HACL);
   i0=3; bM=b(i0+1:i0+LM+1); sM=se(i0+1:i0+LM+1);
   bQ=b(i0+LM+2:end);        sQ=se(i0+LM+2:end);
   pp('[%s] N=%d   free DL on BOTH legs, lags 0..%d', lab, N, LM);
   pp('  IMPORT   d p_M : coef %s', sprintf('%+0.4f ', bM));
   pp('                 : t    %s', sprintf('%+0.2f ', bM./sM));
   pp('  DOMESTIC d p_Q : coef %s', sprintf('%+0.4f ', bQ));
   pp('                 : t    %s', sprintf('%+0.2f ', bQ./sQ));
   pp('  sum: import %+0.4f (model omega_pc %.4f) | domestic %+0.4f (model 1-omega_pc %.4f)', ...
      sum(bM), OMEGA_PC, sum(bQ), 1-OMEGA_PC);
   pp('  IMPACT SHARE  : import %+0.3f | domestic %+0.3f', bM(1)/sum(bM), bQ(1)/sum(bQ));
   % Wald: are the two impact shares equal?  (delta method on r = bM0/sum(bM) - bQ0/sum(bQ))
   f=@(bb) bb(i0+1)/sum(bb(i0+1:i0+LM+1)) - bb(i0+LM+2)/sum(bb(i0+LM+2:end));
   J=zeros(1,numel(b));
   for q=1:numel(b)
      st=max(1e-7,1e-5*abs(b(q))); bp=b; bp(q)=bp(q)+st; bm=b; bm(q)=bm(q)-st;
      J(q)=(f(bp)-f(bm))/(2*st);
   end
   r=f(b); sr=sqrt(J*V*J');
   pp('  H0: impact shares EQUAL (=> the sluggishness is NOT import-specific): diff %+0.3f (se %.3f) t %+0.2f', r, sr, r/sr);
   % joint test that the DOMESTIC lags 1..8 are all zero (pure-pipeline prediction)
   Rr=zeros(LQ, numel(b)); for q=1:LQ, Rr(q, i0+LM+2+q)=1; end
   w=(Rr*b)'*((Rr*V*Rr')\(Rr*b));
   pp('  H0: DOMESTIC lags 1..%d all zero (the pipeline story requires this): Wald %.2f on %d df (p=%.4f)', ...
      LQ, w, LQ, 1-gammainc(max(w,0)/2, LQ/2));
   Rr2=zeros(LM, numel(b)); for q=1:LM, Rr2(q, i0+1+q)=1; end
   w2=(Rr2*b)'*((Rr2*V*Rr2')\(Rr2*b));
   pp('  H0: IMPORT   lags 1..%d all zero (the CURRENT model requires this): Wald %.2f on %d df (p=%.4f)', ...
      LM, w2, LM, 1-gammainc(max(w2,0)/2, LM/2));
   pp('');
end
pp('DONE %s', datestr(now,31));
fclose(fid);

function [b,se,V]=olshac_local(y,X,L)
   b=X\y; e=y-X*b; XtX=X'*X; S=(X.*e)'*(X.*e);
   for l=1:L, w=1-l/(L+1); G=(X(1+l:end,:).*e(1+l:end))'*(X(1:end-l,:).*e(1:end-l)); S=S+w*(G+G'); end
   V=(XtX\S)/XtX; se=sqrt(diag(V));
end
