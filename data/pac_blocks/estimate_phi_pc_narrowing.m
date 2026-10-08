%% estimate_phi_pc_narrowing.m -- session 2026-07-29, B: can phi_pc be narrowed?
%
% CONTEXT.  Session 2026-07-28 (research/sessions_archive/session_2026-07-28/B_commodity_cpi_passthrough.md §5.2)
% obtained phi_pc = 0.764, 95% CI [0.48, 1.00], by INVERTING ONE MOMENT: the model's impact
% consumer ERPT, linear in phi_pc as  ERPT(h=0) ~= 0.0923 - 0.0836*phi_pc, set equal to the
% full-sample HFCE distributed-lag impact coefficient 0.0284 (se 0.0120).  The CI is nearly the
% whole admissible range, so the remedy would add an unpinnable degree of freedom.
%
% ROUTE 0  reproduce the [0.48,1.00] inversion exactly, and decompose WHERE the width comes from.
% ROUTE A  BORDER-INHERITED TIMING.  Border and consumer distributed lags on the SAME TWI
%          regressors, SAME sample, STACKED with a JOINT HAC covariance.  Convert to cumulative
%          dynamic multipliers.  The model implies exactly
%               cum^C_h = omega * sum_{k<=h} w_k(phi) * cum^M_{h-k}
%          i.e. the consumer profile IS the border profile through the Koyck pipeline, scaled by
%          the import cost share.  phi = 0 IS the current model.  Classical minimum distance over
%          ALL horizons -> (omega, phi) with se, a J-test of the restriction, a nested test of
%          phi = 0.  (= task 2 restriction AND task 3 min-distance-over-h in one estimator.)
% ROUTE B  DIRECT PIPELINE NLS on the model's own pi_c equation using REALISED import prices.
% ROUTE C  IV variant instrumenting d p_M with TWI lags.
%
% Writes data/pac_blocks/phi_pc_dataprofile.mat for the model-space min distance in
% archive/b4_phi_pc_mindist.m.
%
% UNITS 100*dlog => PERCENT class.  SIGN: TWI UP = APPRECIATION; reported ERPTs are flipped to the
% model's convention (e_level up = depreciation = prices up).
%
% NOTHING HERE LANDS.  No .mod is edited.  b_sr_pm is READ, never re-estimated.
%
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
% Run: matlab -batch "run(fullfile(auspac_paths('root'), 'data/pac_blocks/estimate_phi_pc_narrowing.m'))"

proj = auspac_paths('root');
addpath(fullfile(proj,'data'));
addpath(fullfile(proj,'data','pac_helpers'));

OMEGA_PC = 0.2162;    % au_pac.mod:1551 -- READ
B_SR_PM  = 0.5494;    % CLOSED, read-only
MOD_A = 0.0923; MOD_B = 0.0836;    % model: impact CPI ERPT = MOD_A - MOD_B*phi  (2026-07-28 §5.2)
NL = 8; HMAX = 12; HACL = 8; K = 16;

qk = @(d) year(d)*4 + quarter(d);
nms = {'x10001','A2303940R','A2303730T','A2303729J','FXRTWI_full'};
S = struct();
for i=1:numel(nms)
    [d,v] = get_series(nms{i});
    ok = ~isnan(v) & ~isnat(d);
    S.(nms{i}) = containers.Map(qk(d(ok)), v(ok));
end
kall = (1970*4+1):(2026*4+2);
G = nan(numel(kall), numel(nms));
for i=1:numel(nms)
    m = S.(nms{i});
    for t=1:numel(kall), if isKey(m,kall(t)), G(t,i)=m(kall(t)); end, end
end
cpi = G(:,1); pC = G(:,2); pQ = G(:,3); pM = G(:,4); twi = G(:,5);

dl    = @(x) 100*[NaN; diff(log(x))];
d_cpi = dl(cpi); d_pC = dl(pC); d_pQ = dl(pQ); d_pM = dl(pM); d_twi = dl(twi);
lpC = log(pC); lpQ = log(pQ); lpM = log(pM);
pCstar = (1-OMEGA_PC)*lpQ + OMEGA_PC*lpM;
EC  = [NaN; pCstar(1:end-1) - lpC(1:end-1)];

qd  = datetime(floor((kall-1)/4), mod(kall-1,4)*3+1, 1)';
qtr = mod(kall-1,4)'+1;
D2 = double(qtr==2); D3 = double(qtr==3); D4 = double(qtr==4);
DGST = double(qd==datetime(2000,7,1));   % model handles this with alpha_GST*tau_GST_gap

fid = fopen(fullfile(proj,'data','pac_blocks','results_phi_pc_narrowing.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

pp('=================================================================================');
pp('estimate_phi_pc_narrowing.m   run %s', datestr(now,31));
pp('omega_pc = %.4f (READ)   b_sr_pm = %.4f (CLOSED, read-only)', OMEGA_PC, B_SR_PM);
pp('model map: impact CPI ERPT = %.4f - %.4f*phi_pc   (2026-07-28 sec 5.2)', MOD_A, MOD_B);
pp('=================================================================================');
pp('');

%% ================================ ROUTE 0 ================================
pp('---------------- ROUTE 0: reproduce [0.48,1.00] and locate its width ----------------');
TGT = [0.0284 0.0120; 0.0011 0.0066];
TNM = {'HFCE impact, full sample','HFCE impact, 1993Q2+  '};
for i=1:2
   ph = (MOD_A - TGT(i,1))/MOD_B;  sph = TGT(i,2)/MOD_B;
   pp('  target %s = %+0.4f (se %.4f) -> phi = %.4f (se %.4f)  95%%CI [%.3f, %.3f]', ...
      TNM{i}, TGT(i,1), TGT(i,2), ph, sph, ph-1.96*sph, ph+1.96*sph);
end
pp('  width is ENTIRELY 2*1.96*se(target)/%.4f.  |d ERPT/d phi| = %.4f = %.1fx the target se,', ...
   MOD_B, MOD_B, MOD_B/TGT(1,2));
pp('  so the objective is NOT flat and phi is locally well identified.  The binding constraint is');
pp('  the PRECISION OF THE DATA MOMENT, not identification.');
pp('  a 95%% width of 0.20 needs se(target) <= %.4f, i.e. a %.1fx se reduction (~%.0fx more obs).', ...
   0.20*MOD_B/(2*1.96), TGT(1,2)/(0.20*MOD_B/(2*1.96)), (TGT(1,2)/(0.20*MOD_B/(2*1.96)))^2);
pp('');

%% ============ ROUTE A ============
SAVE = struct();
for cfg = 1:4
   switch cfg
     case 1, msk = true(numel(kall),1); lab='full';    usegst=false; ycon=d_pC;  ynm='HFCE';
     case 2, msk = true(numel(kall),1); lab='full';    usegst=true;  ycon=d_pC;  ynm='HFCE';
     case 3, msk = qd>=datetime(1993,4,1); lab='1993Q2+'; usegst=true; ycon=d_pC; ynm='HFCE';
     case 4, msk = true(numel(kall),1); lab='full';    usegst=true;  ycon=d_cpi; ynm='CPI';
   end
   pp('---------------- ROUTE A [%s | %s | GSTdum=%d] ----------------', ynm, lab, usegst);

   Zt = []; for j=0:NL, Zt=[Zt, [nan(j,1); d_twi(1:end-j)]]; end
   pre = [ones(numel(kall),1), d_pQ];
   if usegst, pre = [pre, DGST]; end
   if cfg==4, pre = [pre, D2, D3, D4]; end
   XM = [pre(:,1), [NaN; d_pM(1:end-1)],  pre(:,2:end), Zt];
   XC = [pre(:,1), [NaN; ycon(1:end-1)],  pre(:,2:end), Zt];
   g = all(isfinite([d_pM, ycon, XM, XC]),2) & msk;
   yM = d_pM(g); yC = ycon(g); xM = XM(g,:); xC = XC(g,:); N = sum(g);

   bM = xM\yM; eM = yM-xM*bM;  bC = xC\yC; eC = yC-xC*bC;
   kM = size(xM,2); kC = size(xC,2);
   Wsc = [xM.*eM, xC.*eC];
   Ssc = Wsc'*Wsc;
   for l=1:HACL
      w = 1-l/(HACL+1); Gm = Wsc(1+l:end,:)'*Wsc(1:end-l,:); Ssc = Ssc + w*(Gm+Gm');
   end
   Dm = blkdiag(xM'*xM, xC'*xC);
   Vb = (Dm\Ssc)/Dm; b = [bM; bC];
   iRhoM = 2; iRhoC = kM+2;
   iG_M  = (kM-NL):kM;  iG_C = kM + ((kC-NL):kC);
   seb = sqrt(diag(Vb));
   pp('  N=%d | border rho=%+0.3f g0=%+0.4f (t %+0.2f) | consumer rho=%+0.3f g0=%+0.4f (t %+0.2f)', ...
      N, b(iRhoM), b(iG_M(1)), b(iG_M(1))/seb(iG_M(1)), b(iRhoC), b(iG_C(1)), b(iG_C(1))/seb(iG_C(1)));

   cumfun = @(bb) local_cumprof(bb, iRhoM, iG_M, iRhoC, iG_C, NL, HMAX);
   [cM0, cC0] = cumfun(b);
   nb = numel(b); Jc = zeros(2*(HMAX+1), nb);
   for q=1:nb
      st = max(1e-6, 1e-5*abs(b(q))); bp=b; bp(q)=bp(q)+st; bm=b; bm(q)=bm(q)-st;
      [a1,a2]=cumfun(bp); [c1,c2]=cumfun(bm);
      Jc(:,q) = ([a1;a2]-[c1;c2])/(2*st);
   end
   Vc = Jc*Vb*Jc';
   iC = (HMAX+2):(2*(HMAX+1));
   seC = sqrt(diag(Vc(iC,iC)));
   pp('  cumulative ERPT (model sign, permanent 1%% depreciation), h=0..%d', HMAX);
   pp('    border  : %s', sprintf('%+0.3f ', cM0));
   pp('    consumer: %s', sprintf('%+0.4f ', cC0));
   pp('    se cons : %s', sprintf(' %0.4f ', seC));

   Wt = eye(HMAX+1); ph_grid = 0:0.005:0.97;
   om = NaN; ph = NaN; Om = [];
   for pass = 1:4
      Jbest = Inf; ob=NaN; pb=NaN;
      for phv = ph_grid
         cMv = local_Kmat(phv,HMAX)*cM0(:);
         o = (cMv'*Wt*cC0(:))/(cMv'*Wt*cMv);
         r = cC0(:) - o*cMv; Jv = r'*Wt*r;
         if Jv < Jbest, Jbest=Jv; ob=o; pb=phv; end
      end
      om = ob; ph = pb;
      A  = [ -om*local_Kmat(ph,HMAX), eye(HMAX+1) ];
      Om = A*Vc*A'; Om = (Om+Om')/2;
      Om = Om + 1e-10*eye(HMAX+1)*max(trace(Om)/(HMAX+1), eps);
      Wt = pinv(Om);
   end
   cMv = local_Kmat(ph,HMAX)*cM0(:);
   r = cC0(:) - om*cMv; Jstat = r'*Wt*r;
   Gth = zeros(HMAX+1,2); Gth(:,1) = -cMv;
   st = 1e-4; php = min(ph+st,0.995); phm = max(ph-st,0);
   Gth(:,2) = -om*((local_Kmat(php,HMAX)-local_Kmat(phm,HMAX))*cM0(:))/(php-phm);
   Vth = pinv(Gth'*Wt*Gth); se_om = sqrt(Vth(1,1)); se_ph = sqrt(Vth(2,2));
   dfJ = (HMAX+1)-2;
   pp('  CMD over h=0..%d : omega=%.4f (se %.4f)  PHI=%.4f (se %.4f)  95%%CI [%.3f, %.3f]', ...
      HMAX, om, se_om, ph, se_ph, ph-1.96*se_ph, ph+1.96*se_ph);
   pp('    J = %.2f on %d df (p=%.4f)  <- tests the border-inherited-timing restriction itself', ...
      Jstat, dfJ, 1-chi2cdf_local(Jstat,dfJ));
   pp('    omega vs model omega_pc=%.4f : %+0.2f sd', OMEGA_PC, (om-OMEGA_PC)/se_om);
   cM00 = local_Kmat(0,HMAX)*cM0(:);
   om0 = (cM00'*Wt*cC0(:))/(cM00'*Wt*cM00);
   r0 = cC0(:)-om0*cM00; J0 = r0'*Wt*r0;
   pp('    nested phi=0 (CURRENT MODEL): omega=%.4f  J0=%.2f on %d df ; J0-J=%.2f on 1 df (p=%.4f)', ...
      om0, J0, dfJ+1, max(J0-Jstat,0), 1-chi2cdf_local(max(J0-Jstat,0),1));
   pp('    implied impact CPI ERPT at phi = %.4f (se %.4f)   [data moment se was 0.0120]', ...
      MOD_A-MOD_B*ph, MOD_B*se_ph);
   pp('');
   if cfg==2
      SAVE.cC=cC0(:); SAVE.VcC=Vc(iC,iC); SAVE.cM=cM0(:); SAVE.N=N; SAVE.HMAX=HMAX;
   end
end

%% ============ ROUTE B ============
pp('---------------- ROUTE B: direct Koyck-pipeline NLS on the pi_c equation ----------------');
pp('  d p_C = c + a*d p_Q + b_EC*(p_C_star(-1)-p_C(-1)) + omega*PIPE(phi) + gst*D + e');
pp('  PIPE_t = sum_{k=0..%d} w_k d p_M_{t-k},  w_k = (1-phi)phi^k normalised', K);
LagM = nan(numel(kall), K+1);
for k=0:K, LagM(:,k+1) = [nan(k,1); d_pM(1:end-k)]; end
Bcfg = { 'HFCE full   ', d_pC,  true(numel(kall),1),      true , false;
         'HFCE full   ', d_pC,  true(numel(kall),1),      false, false;
         'HFCE 1993Q2+', d_pC,  qd>=datetime(1993,4,1),   true , false;
         'CPI  full   ', d_cpi, true(numel(kall),1),      true , true  };
for c = 1:size(Bcfg,1)
   y = Bcfg{c,2}; msk = Bcfg{c,3}; usegst = Bcfg{c,4}; seas = Bcfg{c,5};
   base = [ones(numel(kall),1), d_pQ, EC];
   if usegst, base=[base, DGST]; end
   if seas,   base=[base, D2,D3,D4]; end
   g = all(isfinite([y, base, LagM]),2) & msk;
   yy = y(g); BB = base(g,:); LL = LagM(g,:); N = sum(g); nb0 = size(BB,2);

   Xu = [BB, LL(:,1:NL+1)];
   [bu, seu] = olshac_local(yy, Xu, HACL);
   du = bu(nb0+1:end); dse = seu(nb0+1:end);
   pp('  [%s GST%d] N=%d  UNRESTRICTED d p_M lags 0..%d', Bcfg{c,1}, usegst, N, NL);
   pp('    coef: %s', sprintf('%+0.4f ', du));
   pp('    t   : %s', sprintf('%+0.2f ', du./dse));
   pp('    sum(0..%d) = %+0.4f (model omega_pc %.4f)  impact share = %+0.3f', ...
      NL, sum(du), OMEGA_PC, du(1)/sum(du));

   phg = 0:0.002:0.98; ssr = nan(size(phg));
   for i=1:numel(phg)
      P = LL*local_w(phg(i),K); X = [BB, P]; bb = X\yy; e = yy-X*bb; ssr(i)=e'*e;
   end
   [~,ix] = min(ssr); phh = phg(ix);
   P = LL*local_w(phh,K); X = [BB,P]; bb = X\yy; e = yy-X*bb;
   th = [bb; phh]; nth = numel(th);
   fmod = @(t) [BB, LL*local_w(t(end),K)]*t(1:end-1);
   Gm = zeros(N,nth);
   for q=1:nth
      s = max(1e-6,1e-5*abs(th(q))); tp=th; tp(q)=tp(q)+s; tm=th; tm(q)=tm(q)-s;
      Gm(:,q) = (fmod(tp)-fmod(tm))/(2*s);
   end
   Sc = Gm.*e; Sh = Sc'*Sc;
   for l=1:HACL, wl=1-l/(HACL+1); Gg=Sc(1+l:end,:)'*Sc(1:end-l,:); Sh=Sh+wl*(Gg+Gg'); end
   GG = Gm'*Gm; Vth = (GG\Sh)/GG; seth = sqrt(diag(Vth));
   om_h = bb(end); se_om = seth(end-1); se_ph = seth(end);
   pp('    KOYCK NLS: PHI = %.4f (HAC se %.4f) 95%%CI [%.3f, %.3f] | omega = %.4f (se %.4f)', ...
      phh, se_ph, phh-1.96*se_ph, phh+1.96*se_ph, om_h, se_om);
   pp('      impact weight omega*(1-phi) = %.4f | mean lag %.2f q | R2 = %.4f', ...
      om_h*(1-phh), phh/max(1-phh,1e-6), 1-var(e)/var(yy));
   pp('      implied impact CPI ERPT (model map) = %.4f (se %.4f)', MOD_A-MOD_B*phh, MOD_B*se_ph);
   wk = local_w(phh,K); wk = wk(1:NL+1);
   pp('      geometric restriction check, free DL minus omega*w_k: %s', ...
      sprintf('%+0.4f ', du - om_h*wk));
   pp('');
end

%% ============ ROUTE C ============
pp('---------------- ROUTE C: IV pipeline (d p_M instrumented by dlog TWI lags 0..%d) ----------------', NL);
Zt = []; for j=0:NL, Zt=[Zt, [nan(j,1); d_twi(1:end-j)]]; end
base = [ones(numel(kall),1), d_pQ, EC, DGST];
g = all(isfinite([d_pC, base, LagM, Zt]),2);
yy = d_pC(g); BB = base(g,:); LL = LagM(g,:); ZZ = [BB, Zt(g,:)]; N = sum(g);
phg = 0:0.002:0.98; jv = nan(size(phg));
for i=1:numel(phg)
   P = LL*local_w(phg(i),K); X = [BB,P];
   Ph = ZZ*(ZZ\X); bb = Ph\yy; e = yy-X*bb;
   jv(i) = (e'*ZZ)*((ZZ'*ZZ)\(ZZ'*e))/(e'*e/N);
end
[~,ix] = min(jv); phiv = phg(ix);
P = LL*local_w(phiv,K); X = [BB,P]; Ph = ZZ*(ZZ\X); bb = Ph\yy;
pp('  N=%d  IV/GMM PHI = %.4f | omega = %.4f | impact omega*(1-phi) = %.4f', ...
   N, phiv, bb(end), bb(end)*(1-phiv));
set95 = phg(jv <= min(jv)+3.84);
pp('  J(phi) min %.3f at phi=%.3f ; 95%% criterion-inversion set [%.3f, %.3f] (width %.3f)', ...
   min(jv), phiv, min(set95), max(set95), max(set95)-min(set95));
pp('  J(phi) at phi=0: %.3f ; at 0.5: %.3f ; at 0.75: %.3f ; at 0.9: %.3f', ...
   jv(phg==0), jv(abs(phg-0.5)<1e-9), jv(abs(phg-0.75)<1e-9), jv(abs(phg-0.9)<1e-9));
pp('');

save(fullfile(proj,'data','pac_blocks','phi_pc_dataprofile.mat'), '-struct', 'SAVE');
pp('wrote data/pac_blocks/phi_pc_dataprofile.mat');
pp('DONE %s', datestr(now,31));
fclose(fid);

%% ---------------------------------- helpers ----------------------------------
function w = local_w(phi, K)
   phi = min(max(phi,0),0.995);
   w = ((1-phi)*phi.^(0:K))';
   w = w/sum(w);
end
function M = local_Kmat(phi, H)
   w = local_w(phi,H);
   M = zeros(H+1);
   for i=0:H
      for j=0:i, M(i+1,j+1) = w(i-j+1); end
   end
end
function [cM, cC] = local_cumprof(b, iRhoM, iG_M, iRhoC, iG_C, NL, H)
   gM=b(iG_M); rM=b(iRhoM); gC=b(iG_C); rC=b(iRhoC);
   tM=zeros(H+1,1); tC=zeros(H+1,1);
   for h=0:H
      sM=0; sC=0;
      for j=0:min(h,NL)
         sM = sM + gM(j+1)*rM^(h-j);
         sC = sC + gC(j+1)*rC^(h-j);
      end
      tM(h+1)=sM; tC(h+1)=sC;
   end
   cM = -cumsum(tM); cC = -cumsum(tC);
end
function p = chi2cdf_local(x,k)
   p = gammainc(max(x,0)/2, k/2);
end
function [b, se, V] = olshac_local(y, X, L)
   b = X\y; e = y-X*b; XtX = X'*X; S = (X.*e)'*(X.*e);
   for l=1:L, w=1-l/(L+1); G=(X(1+l:end,:).*e(1+l:end))'*(X(1:end-l,:).*e(1:end-l)); S=S+w*(G+G'); end
   V = (XtX\S)/XtX; se = sqrt(diag(V));
end
