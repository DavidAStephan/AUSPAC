%% estimate_phi_pc_narrowing2.m -- session 2026-07-29, B, PASS 2.
%
% Pass 1 (estimate_phi_pc_narrowing.m) gave THREE mutually inconsistent answers:
%   Route A (border-restricted CMD on TWI profiles) : phi = 0.78 (se 0.037)   -- TIGHT
%   Route B (direct Koyck NLS on realised d p_M)    : phi = 0.76 (se 0.117)   -- LOOSE
%   Route C (IV, d p_M instrumented by TWI)         : phi = 0.00              -- OPPOSITE
% and Route B on the 1993Q2+ window gave phi = 0.00 (se 0.94).
%
% This pass isolates the cause and prices the honest interval.  Three things are wrong with the
% pass-1 Route A that must be fixed before its tight interval can be believed:
%
%  (i)  Omega (the CMD weight) is built from 13 cumulative multipliers that are functions of only
%       10 free reduced-form coefficients per equation, so Omega is RANK DEFICIENT.  pinv on a
%       near-singular Omega puts enormous weight on near-null directions.  FIX: eigenvalue floor,
%       plus a well-conditioned SUBSET of horizons, plus a diagonal-weight cross-check.
%  (ii) omega is left FREE, but the model FIXES it (omega_pc = 0.2162) and the Koyck weights sum
%       to one, so the model cannot buy fit by shrinking the long run.  FIX: also estimate phi with
%       omega CONSTRAINED to omega_pc, which is the only version the model can actually deliver.
%  (iii)The pass-1 consumer equation carries an own AR(1) (rho_C = 0.556, large).  The model's pi_c
%       equation has NO own lag.  So part of the slow consumer ERPT profile that pass 1 attributed
%       to an import pipeline is really CONSUMER-INFLATION PERSISTENCE, which the remedy does not
%       add.  FIX: re-run the consumer equation in the model's own form (no AR), and separately
%       run Route B WITH an AR term to see how much phi and rho trade off.
%
% Also: moving-block bootstrap of the Route B phi (the honest small-sample interval), and a formal
% full-vs-1993Q2+ stability comparison.
%
% NOTHING LANDS.  b_sr_pm and omega_pc are READ.
%
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
% Run: matlab -batch "run(fullfile(auspac_paths('root'), 'data/pac_blocks/estimate_phi_pc_narrowing2.m'))"

proj = auspac_paths('root');
addpath(fullfile(proj,'data')); addpath(fullfile(proj,'data','pac_helpers'));
rng(20260729,'twister');

OMEGA_PC = 0.2162; MOD_A = 0.0923; MOD_B = 0.0836;
NL = 8; HACL = 8; K = 16;

qk = @(d) year(d)*4 + quarter(d);
nms = {'x10001','A2303940R','A2303730T','A2303729J','FXRTWI_full'};
S = struct();
for i=1:numel(nms)
    [d,v] = get_series(nms{i}); ok = ~isnan(v)&~isnat(d);
    S.(nms{i}) = containers.Map(qk(d(ok)), v(ok));
end
kall = (1970*4+1):(2026*4+2);
G = nan(numel(kall),numel(nms));
for i=1:numel(nms)
    m = S.(nms{i}); for t=1:numel(kall), if isKey(m,kall(t)), G(t,i)=m(kall(t)); end, end
end
cpi=G(:,1); pC=G(:,2); pQ=G(:,3); pM=G(:,4); twi=G(:,5);
dl=@(x) 100*[NaN; diff(log(x))];
d_cpi=dl(cpi); d_pC=dl(pC); d_pQ=dl(pQ); d_pM=dl(pM); d_twi=dl(twi);
lpC=log(pC); lpQ=log(pQ); lpM=log(pM);
EC = [NaN; ((1-OMEGA_PC)*lpQ(1:end-1)+OMEGA_PC*lpM(1:end-1)) - lpC(1:end-1)];
qd = datetime(floor((kall-1)/4), mod(kall-1,4)*3+1, 1)';
qtr= mod(kall-1,4)'+1; D2=double(qtr==2); D3=double(qtr==3); D4=double(qtr==4);
DGST = double(qd==datetime(2000,7,1));

fid = fopen(fullfile(proj,'data','pac_blocks','results_phi_pc_narrowing2.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));
pp('==============================================================================');
pp('estimate_phi_pc_narrowing2.m  run %s', datestr(now,31));
pp('==============================================================================');
pp('');

%% ============ A2: border-restricted CMD, conditioned, +/- consumer AR, +/- omega fixed ============
HS = [0 1 2 3 4 6 8 12];    % well-conditioned horizon subset
pp('---- ROUTE A2: border-restricted CMD.  moments = cumulative ERPT at h = %s', mat2str(HS));
pp('     Omega eigenvalue-floored at 1e-3*max(eig); diagonal-W cross-check reported.');
pp('');
for cfg = 1:4
   switch cfg
     case 1, msk=true(numel(kall),1); lab='full   '; consAR=true;  ycon=d_pC;
     case 2, msk=true(numel(kall),1); lab='full   '; consAR=false; ycon=d_pC;   % MODEL FORM (no AR)
     case 3, msk=qd>=datetime(1993,4,1); lab='1993Q2+'; consAR=true;  ycon=d_pC;
     case 4, msk=qd>=datetime(1993,4,1); lab='1993Q2+'; consAR=false; ycon=d_pC;
   end
   Zt=[]; for j=0:NL, Zt=[Zt,[nan(j,1); d_twi(1:end-j)]]; end
   XM = [ones(numel(kall),1), [NaN; d_pM(1:end-1)], d_pQ, DGST, Zt];
   if consAR
      XC = [ones(numel(kall),1), [NaN; ycon(1:end-1)], d_pQ, DGST, Zt];
   else
      XC = [ones(numel(kall),1), EC,                   d_pQ, DGST, Zt];   % model form: EC, no AR
   end
   g = all(isfinite([d_pM,ycon,XM,XC]),2)&msk;
   yM=d_pM(g); yC=ycon(g); xM=XM(g,:); xC=XC(g,:); N=sum(g);
   bM=xM\yM; eM=yM-xM*bM; bC=xC\yC; eC=yC-xC*bC;
   kM=size(xM,2); kC=size(xC,2);
   W=[xM.*eM, xC.*eC]; Ssc=W'*W;
   for l=1:HACL, w=1-l/(HACL+1); Gm=W(1+l:end,:)'*W(1:end-l,:); Ssc=Ssc+w*(Gm+Gm'); end
   Dm=blkdiag(xM'*xM, xC'*xC); Vb=(Dm\Ssc)/Dm; b=[bM;bC];
   iRhoM=2; iG_M=(kM-NL):kM; iG_C=kM+((kC-NL):kC);
   if consAR, iRhoC=kM+2; else, iRhoC=0; end   % 0 => no own lag, rho_C := 0

   cf = @(bb) local_cumprof(bb,iRhoM,iG_M,iRhoC,iG_C,NL,max(HS));
   [cM0,cC0]=cf(b);
   nb=numel(b); H=max(HS); Jc=zeros(2*(H+1),nb);
   for q=1:nb
      st=max(1e-6,1e-5*abs(b(q))); bp=b; bp(q)=bp(q)+st; bm=b; bm(q)=bm(q)-st;
      [a1,a2]=cf(bp); [c1,c2]=cf(bm); Jc(:,q)=([a1;a2]-[c1;c2])/(2*st);
   end
   Vc=Jc*Vb*Jc'; sel=[HS+1, (H+1)+HS+1];
   Vs=Vc(sel,sel); cMs=cM0(HS+1); cCs=cC0(HS+1); nm=numel(HS);
   iCs=(nm+1):(2*nm);
   pp('  [%s | consumer AR = %d] N=%d  rho_C=%s', lab, consAR, N, ...
       ternary(consAR, sprintf('%+0.3f', b(max(iRhoC,1))), 'n/a (model form)'));
   pp('    border cum   : %s', sprintf('%+0.3f ', cMs));
   pp('    consumer cum : %s', sprintf('%+0.4f ', cCs));
   pp('    se consumer  : %s', sprintf(' %0.4f ', sqrt(diag(Vs(iCs,iCs)))));
   for mode = 1:3
      switch mode
        case 1, fixom=false; useGLS=true;  mn='GLS, omega free  ';
        case 2, fixom=true;  useGLS=true;  mn='GLS, omega=0.2162';
        case 3, fixom=false; useGLS=false; mn='DIAG, omega free ';
      end
      R = local_cmd(cM0, cCs, Vs, HS, fixom, OMEGA_PC, useGLS);
      pp('    %s : omega=%+0.4f (se %.4f)  PHI=%.4f (se %.4f) 95%%CI [%.3f, %.3f] | J=%.2f/%d p=%.3f | condOm=%.1e', ...
         mn, R.om, R.se_om, R.ph, R.se_ph, R.ph-1.96*R.se_ph, R.ph+1.96*R.se_ph, R.J, R.df, 1-gammainc(max(R.J,0)/2,R.df/2), R.cond);
      pp('        nested phi=0 (CURRENT MODEL): J0=%.2f ; J0-J=%.2f on 1 df (p=%.4f)', R.J0, max(R.J0-R.J,0), 1-gammainc(max(R.J0-R.J,0)/2,0.5));
   end
   pp('');
end

%% ============ B2: Route B with and without a competing AR term; block bootstrap ============
pp('---- ROUTE B2: direct Koyck NLS; does phi survive letting pi_c persistence compete? ----');
LagM=nan(numel(kall),K+1); for k=0:K, LagM(:,k+1)=[nan(k,1); d_pM(1:end-k)]; end
phg=0:0.005:0.98;
Bc = { 'full   ', true(numel(kall),1), false;
       'full   ', true(numel(kall),1), true ;
       '1993Q2+', qd>=datetime(1993,4,1), false;
       '1993Q2+', qd>=datetime(1993,4,1), true };
BOOT = struct();
for c=1:size(Bc,1)
   msk=Bc{c,2}; withAR=Bc{c,3};
   base=[ones(numel(kall),1), d_pQ, EC, DGST];
   if withAR, base=[base, [NaN; d_pC(1:end-1)]]; end
   g=all(isfinite([d_pC,base,LagM]),2)&msk;
   yy=d_pC(g); BB=base(g,:); LL=LagM(g,:); N=sum(g);
   [ph, om, ssrv] = local_koyck(yy,BB,LL,phg,K);
   % HAC Wald
   [se_ph, se_om] = local_koyck_se(yy,BB,LL,ph,K,HACL);
   % criterion-inversion (profile-SSR) 95% set, HAC-scaled by the ratio Wald-se to Hessian-se
   ssr0=min(ssrv); kpar=size(BB,2)+2;
   hess_se = local_profile_se(phg, ssrv, N, kpar);
   infl = se_ph/max(hess_se,1e-9);
   thr = ssr0*(1 + 3.84*infl^2/(N-kpar));
   inset = phg(ssrv<=thr);
   % moving-block bootstrap
   L_blk=8; NB=1500; phb=nan(NB,1);
   Xfull=[BB, LL];
   for bI=1:NB
      idx=local_mbb(N,L_blk);
      [phb(bI),~,~]=local_koyck(yy(idx),BB(idx,:),LL(idx,:),phg,K);
   end
   qb=quantile(phb,[0.025 0.5 0.975]);
   pp('  [%s | AR term %d] N=%d  PHI=%.4f  omega=%.4f', Bc{c,1}, withAR, N, ph, om);
   if withAR, arc = BB\yy; pp('        (rho_pi_c coefficient in the same regression = %+0.3f)', arc(end)); end
   pp('        HAC Wald se=%.4f -> 95%%CI [%.3f, %.3f]  (width %.3f)', se_ph, ph-1.96*se_ph, ph+1.96*se_ph, 2*1.96*se_ph);
   pp('        profile-SSR 95%% set [%.3f, %.3f] (width %.3f)', min(inset), max(inset), max(inset)-min(inset));
   pp('        moving-block bootstrap (L=%d, B=%d): median %.3f, 95%%CI [%.3f, %.3f] (width %.3f)', ...
      L_blk, NB, qb(2), qb(1), qb(3), qb(3)-qb(1));
   pp('        implied impact CPI ERPT = %.4f ; bootstrap 95%% [%.4f, %.4f]', ...
      MOD_A-MOD_B*ph, MOD_A-MOD_B*qb(3), MOD_A-MOD_B*qb(1));
   BOOT.(sprintf('c%d',c)) = phb;
   pp('');
end
pp('  full-vs-1993Q2+ (no AR): bootstrap P(phi_full > phi_1993) = %.3f ; median gap %+0.3f', ...
   mean(BOOT.c1 > BOOT.c3), median(BOOT.c1)-median(BOOT.c3));
pp('');

%% ============ D: long-run level check (is only the TIMING wrong?) ============
pp('---- D: long-run consumer ERPT level check (model 0.1610 at Q200) ----');
Zt=[]; for j=0:NL, Zt=[Zt,[nan(j,1); d_twi(1:end-j)]]; end
for ss=1:2
   if ss==1, msk=true(numel(kall),1); lab='full   '; else, msk=qd>=datetime(1993,4,1); lab='1993Q2+'; end
   XC=[ones(numel(kall),1), [NaN; d_pC(1:end-1)], d_pQ, DGST, Zt];
   g=all(isfinite([d_pC,XC]),2)&msk; y=d_pC(g); X=XC(g,:);
   [bb,~,V]=olshac_local(y,X,HACL);
   ng=size(X,2)-NL; gC=bb(ng:end); rho=bb(2);
   lr = -sum(gC)/(1-rho);
   % delta method
   J=zeros(1,numel(bb)); J(ng:end)=-1/(1-rho); J(2)=-sum(gC)/(1-rho)^2;
   se=sqrt(J*V*J');
   pp('  [%s] long-run consumer ERPT = %+0.4f (se %.4f) ; model 0.1610 is %+0.2f sd away', ...
      lab, lr, se, (0.1610-lr)/se);
end
pp('');
pp('DONE %s', datestr(now,31));
fclose(fid);

%% ================================ helpers ================================
function s = ternary(c,a,b), if c, s=a; else, s=b; end, end
function w = local_w(phi,K)
   phi=min(max(phi,0),0.995); w=((1-phi)*phi.^(0:K))'; w=w/sum(w);
end
function M = local_Kmat(phi,H)
   w=local_w(phi,H); M=zeros(H+1);
   for i=0:H, for j=0:i, M(i+1,j+1)=w(i-j+1); end, end
end
function [cM,cC]=local_cumprof(b,iRhoM,iG_M,iRhoC,iG_C,NL,H)
   gM=b(iG_M); rM=b(iRhoM); gC=b(iG_C);
   if iRhoC>0, rC=b(iRhoC); else, rC=0; end
   tM=zeros(H+1,1); tC=zeros(H+1,1);
   for h=0:H
      sM=0; sC=0;
      for j=0:min(h,NL), sM=sM+gM(j+1)*rM^(h-j); sC=sC+gC(j+1)*rC^(h-j); end
      tM(h+1)=sM; tC(h+1)=sC;
   end
   cM=-cumsum(tM); cC=-cumsum(tC);
end
function R = local_cmd(cMfull, cCs, Vs, HS, fixom, om_fix, useGLS)
   % cMfull : FULL border cumulative profile on 0..H (H = max(HS))
   % cCs    : consumer cumulative profile at the SELECTED horizons HS
   % Vs     : joint covariance of [cM(HS); cC(HS)]  (2*nm square)
   nm=numel(HS); H=max(HS); iMs=1:nm; iCs=(nm+1):(2*nm);
   phg=0:0.002:0.97;
   Wt = eye(nm);
   if ~useGLS, Wt = diag(1./max(diag(Vs(iCs,iCs)),1e-12)); end
   pred = @(p) local_sub(local_Kmat(p,H)*cMfull(:), HS);
   om=NaN; ph=NaN; Om=[];
   for pass=1:5
      Jb=Inf; ob=NaN; pb=NaN;
      for phv=phg
         cMv=pred(phv);
         if fixom, o=om_fix; else, o=(cMv'*Wt*cCs(:))/(cMv'*Wt*cMv); end
         r=cCs(:)-o*cMv; Jv=r'*Wt*r;
         if Jv<Jb, Jb=Jv; ob=o; pb=phv; end
      end
      om=ob; ph=pb;
      if ~useGLS, break; end
      % dr/d[cM(HS); cC(HS)] : the Koyck filter maps the border profile into each horizon.
      Kf=local_Kmat(ph,H); Kf=Kf(HS+1, HS+1);
      A=[-om*Kf, eye(nm)]; Om=A*Vs*A'; Om=(Om+Om')/2;
      [U,E]=eig(Om); e=real(diag(E)); e=max(e, 1e-3*max(e)); Om=real(U*diag(e)*U');
      Wt=inv(Om);
   end
   if isempty(Om), Om=diag(max(diag(Vs(iCs,iCs)),1e-12)); end
   cMv=pred(ph); r=cCs(:)-om*cMv; J=r'*Wt*r;
   st=1e-4; php=min(ph+st,0.995); phm=max(ph-st,0);
   Gph=-om*(pred(php)-pred(phm))/(php-phm);
   if fixom
      se_ph=sqrt(1/max(Gph'*Wt*Gph,1e-12)); se_om=0;
   else
      Gm=[-cMv, Gph]; Vth=pinv(Gm'*Wt*Gm); se_om=sqrt(Vth(1,1)); se_ph=sqrt(Vth(2,2));
   end
   cM0v=pred(0);
   if fixom, om0=om_fix; else, om0=(cM0v'*Wt*cCs(:))/(cM0v'*Wt*cM0v); end
   r0=cCs(:)-om0*cM0v; J0=r0'*Wt*r0;
   R=struct('om',om,'ph',ph,'se_om',se_om,'se_ph',se_ph,'J',J,'J0',J0, ...
            'df',nm-1-double(~fixom),'cond',cond(Om));
end
function v = local_sub(x, HS)
   v = x(HS+1); v = v(:);
end
function [ph, om, ssrv] = local_koyck(yy,BB,LL,phg,K)
   ssrv=nan(size(phg));
   for i=1:numel(phg)
      X=[BB, LL*local_w(phg(i),K)]; b=X\yy; e=yy-X*b; ssrv(i)=e'*e;
   end
   [~,ix]=min(ssrv); ph=phg(ix);
   X=[BB, LL*local_w(ph,K)]; b=X\yy; om=b(end);
end
function [se_ph, se_om] = local_koyck_se(yy,BB,LL,ph,K,HACL)
   X=[BB, LL*local_w(ph,K)]; b=X\yy; e=yy-X*b; th=[b; ph]; N=numel(yy); nth=numel(th);
   f=@(t) [BB, LL*local_w(t(end),K)]*t(1:end-1);
   Gm=zeros(N,nth);
   for q=1:nth
      s=max(1e-6,1e-5*abs(th(q))); tp=th; tp(q)=tp(q)+s; tm=th; tm(q)=tm(q)-s;
      Gm(:,q)=(f(tp)-f(tm))/(2*s);
   end
   Sc=Gm.*e; Sh=Sc'*Sc;
   for l=1:HACL, wl=1-l/(HACL+1); Gg=Sc(1+l:end,:)'*Sc(1:end-l,:); Sh=Sh+wl*(Gg+Gg'); end
   GG=Gm'*Gm; V=(GG\Sh)/GG; s=sqrt(diag(V)); se_ph=s(end); se_om=s(end-1);
end
function se = local_profile_se(phg, ssrv, N, kpar)
   [s0,ix]=min(ssrv); sig2=s0/(N-kpar);
   thr=s0+sig2; in=phg(ssrv<=thr);
   se=max((max(in)-min(in))/2, 1e-4);
end
function idx = local_mbb(N,L)
   nb=ceil(N/L); idx=[];
   for i=1:nb
      st=randi(max(N-L+1,1)); idx=[idx, st:min(st+L-1,N)];
   end
   idx=idx(1:N)';
end
function [b,se,V]=olshac_local(y,X,L)
   b=X\y; e=y-X*b; XtX=X'*X; S=(X.*e)'*(X.*e);
   for l=1:L, w=1-l/(L+1); G=(X(1+l:end,:).*e(1+l:end))'*(X(1:end-l,:).*e(1:end-l)); S=S+w*(G+G'); end
   V=(XtX\S)/XtX; se=sqrt(diag(V));
end
