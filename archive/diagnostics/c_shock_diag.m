% c_shock_diag.m -- SHOCK-SCALE DIAGNOSTIC (session 2026-07-27, item C).
% Measures declared vs replay-implied shock magnitudes, root-causes the large ratios,
% and does the exact (non-Monte-Carlo) variance decomposition of the published fan.
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "c_shock_diag"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/archive'; cd(HERE);
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
prm=@(p) M_.params(strcmp(M_.param_names,p));

fid=fopen('diagnostics/c_shock_diag.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));

% ---------- 0. does Sigma_e enter T/R at all? ----------
p('=== 0. Sigma_e independence of T,R (BK claim) ===');
sd_dec_all = sqrt(diag(M_.Sigma_e));
M2=M_; M2.Sigma_e = M_.Sigma_e*100;                     % 10x every stderr
g1b=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M2.params, ss, ...
        M2.dynamic_g1_sparse_rowval, M2.dynamic_g1_sparse_colval, M2.dynamic_g1_sparse_colptr));
Tb2=-(g1b(:,n+1:2*n)\g1b(:,1:n));
p('  max|T - T(Sigma_e*100)| = %.3e  (T built from M_.params only; Sigma_e is not an argument)', max(abs(T(:)-Tb2(:))));
p('  max|eig(T)| = %.6f', max(abs(eig(T))));

% ---------- 1. replay ----------
map = forecast_obsmap('production');
no=size(map,1); oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2)); B=R(oi,ci);
D=load('estimation_data.mat'); ME=load('estimation_meta.mat');
Tn=numel(D.yhat_au); D2=zeros(no,Tn);
for k=1:no, x=D.(map{k,1})(:).'; if map{k,3}, x=x/100; end; D2(k,:)=x; end
dts = ME.meta.sample_start + calquarters(0:Tn-1);
YP=zeros(n,Tn); UV=zeros(ne,Tn); yp=zeros(n,1);
for t=1:Tn
    u=B\(D2(:,t)-T(oi,:)*yp); uv=zeros(ne,1); uv(ci)=u;
    yp=T*yp+R*uv; YP(:,t)=yp; UV(:,t)=uv;
end
uT=UV(:,Tn); y0=YP(:,Tn);

% COVID index set
isCov = (dts>=datetime(2020,1,1)) & (dts<=datetime(2021,12,31));
isPre = (dts< datetime(2020,1,1));
p('');
p('=== 1. replay window: %s .. %s (T=%d); COVID subset 2020Q1-2021Q4 = %d obs ===', ...
   datestr(dts(1),'yyyy-mm'), datestr(dts(end),'yyyy-mm'), Tn, sum(isCov));

% ---------- 2. shock-scale table (all 11 controlled) ----------
p('');
p('=== 2. DECLARED vs REPLAY-IMPLIED magnitude, all controlled shocks ===');
p('  %-12s %10s %10s %8s | %10s %8s | %10s %10s %8s %9s', ...
  'shock','declared','sd_full','ratio','sd_exCOV','ratio','sd_COVID','max|u|','argmax','|uT|/sd');
tabl = struct('name',{},'dec',{},'sdf',{},'sde',{},'sdc',{},'mx',{},'am',{},'rf',{},'re',{});
for k=1:numel(ci)
    kk=ci(k); u=UV(kk,:); dec=sd_dec_all(kk);
    sdf=std(u); sde=std(u(~isCov)); sdc=std(u(isCov));
    [mx,im]=max(abs(u));
    p('  %-12s %10.6f %10.4f %7.1fx | %10.4f %7.1fx | %10.4f %10.4f %9s %8.2fx', ...
      M_.exo_names{kk}, dec, sdf, sdf/dec, sde, sde/dec, sdc, mx, datestr(dts(im),'yyyy-mm'), abs(uT(kk))/sdf);
    tabl(end+1)=struct('name',M_.exo_names{kk},'dec',dec,'sdf',sdf,'sde',sde,'sdc',sdc,'mx',mx,'am',dts(im),'rf',sdf/dec,'re',sde/dec); %#ok<SAGROW>
end

% ---------- 3. observable-side sanity: sd of each observable vs sd of its control shock ----------
p('');
p('=== 3. observable sd vs its control shock sd, and the diagonal loading R(obs,shock) ===');
p('  %-12s %-12s %10s %10s %8s %12s %12s', 'observable','shock','sd(data)','sd(shock)','shk/dat','R(obs,shk)','offdiag_max');
for k=1:no
    rr_=R(oi(k),ci); od=rr_; od(k)=0;
    p('  %-12s %-12s %10.4f %10.4f %7.2fx %12.5f %12.3e', map{k,1}, map{k,2}, std(D2(k,:)), std(UV(ci(k),:)), ...
      std(UV(ci(k),:))/max(std(D2(k,:)),1e-12), R(oi(k),ci(k)), max(abs(od)));
end
p('  cond(B) = %.3e ; rcond(B) = %.3e', cond(B), rcond(B));

% ---------- 4. i_10y one-step forecast-error decomposition ----------
r10=row('i_10y'); rPV=row('pv_i'); rTP=row('tp'); rCP=row('cp_gap');
pred10 = T(r10,:)*[zeros(n,1) YP(:,1:Tn-1)];      % state-only prediction of i_10y
pv_path = YP(rPV,:); tp_path=YP(rTP,:); cp_path=YP(rCP,:);
p('');
p('=== 4. i_10y decomposition over the replay (all %%/q, model units) ===');
p('  sd(i_10y data)          = %.4f   [= au_i10/4, demeaned]', std(D2(9,:)));
p('  sd(state prediction)    = %.4f   [T(i_10y,:)*y(t-1)]', std(pred10));
p('  sd(eps_10y replay)      = %.4f   ratio to declared %.4f = %.1fx', std(UV(col('eps_10y'),:)), sd_dec_all(col('eps_10y')), std(UV(col('eps_10y'),:))/sd_dec_all(col('eps_10y')));
p('  max|resid data - pred - eps| = %.3e  [should be ~0: i_10y row is purely lag-driven + eps_10y]', ...
   max(abs(D2(9,:) - pred10 - UV(col('eps_10y'),:))));
p('  components of the prediction: sd(pv_i)=%.4f  sd(tp)=%.4f  sd(cp_gap)=%.4f', std(pv_path), std(tp_path), std(cp_path));
p('  corr(pred, data) = %.3f ; corr(eps_10y, pred) = %.3f ; R(i_10y,eps_10y)=%.6f', ...
   corr(pred10(:),D2(9,:).'), corr(UV(col('eps_10y'),:).',pred10(:)), R(r10,col('eps_10y')));
p('  var share of the i_10y forecast error explained by |pred| alone: var(pred)/var(eps) = %.2f', var(pred10)/var(UV(col('eps_10y'),:)));

% ---------- 5. pv_i literal term-by-term decomposition ----------
pvterms = { ...
 'b_g_gap',        +0.567536814908; ...
 'b_s_gap',        -0.000052857965; ...
 'b_s_gap_lag',    +0.000437399660; ...
 'b_yhat_nm',      +2.036258836898; ...
 'b_q_m_gap',      +0.044336200048; ...
 'b_yhat_nmk_gap', +0.055387150793; ...
 'b_yhat_dw_gap',  +0.122269190539; ...
 'b_i_gap',        +0.076351449924; ...
 'b_pi_au_gap',    +0.022120028299; ...
 'b_u_gap',        -8.167744334583; ...
 'b_yhat_us',      +0.190051130913; ...
 'ibar',           +1.000000000000; ...
 'piQ',            +0.000122258846; ...
 'pi_m',           -0.000008213615; ...
 'dln_pcom',       +0.000817072540};
Ylag = [zeros(n,1) YP(:,1:Tn-1)];
CONTR = zeros(size(pvterms,1), Tn);
for j=1:size(pvterms,1)
    v = pvterms{j,1};
    if strcmp(v,'ibar'),  x = Ylag(row('ibar'),:);
    elseif strcmp(v,'piQ'), x = Ylag(row('piQ'),:);            % deviation form: (piQ(-1)-pi_ss) == YP is already deviation
    elseif strcmp(v,'pi_m'), x = Ylag(row('pi_m'),:);
    else, x = Ylag(row(v),:);
    end
    CONTR(j,:) = pvterms{j,2} * x;
end
p('');
p('=== 5. pv_i literal, term-by-term contribution over the replay ===');
p('  sd(pv_i from state) = %.4f ; sd(sum of the 15 literal terms) = %.4f ; max|diff| = %.3e', ...
   std(pv_path), std(sum(CONTR,1)), max(abs(pv_path - sum(CONTR,1))));
p('  %-16s %12s %10s %10s %10s %9s', 'term','coef','sd(contr)','max|contr|','corr w pv_i','var share');
[~,ordv] = sort(std(CONTR,0,2),'descend');
for j=ordv.'
    cc = CONTR(j,:);
    p('  %-16s %12.6f %10.4f %10.4f %10.3f %8.1f%%', pvterms{j,1}, pvterms{j,2}, std(cc), max(abs(cc)), ...
      corr(cc(:),pv_path(:)), 100*cov(cc(:),pv_path(:))/var(pv_path)*1);
end
p('  (var share = cov(term,pv_i)/var(pv_i), sums to 100%% by construction)');
% counterfactual: kill the b_u_gap term
pv_nobu = pv_path - CONTR(10,:);
p('  sd(pv_i) with the b_u_gap term removed = %.4f (vs %.4f) ; implied sd(eps_10y) would be %.4f (%.1fx declared)', ...
   std(pv_nobu), std(pv_path), std(D2(9,:) - (pred10 - CONTR(10,:))), std(D2(9,:) - (pred10 - CONTR(10,:)))/sd_dec_all(col('eps_10y')));
p('  sd(b_u_gap) over the replay = %.4f (fraction class) ; sd(100*b_u_gap) = %.2f pp ; sd(u_gap)=%.4f ; sd(u_meas_rep data)=%.4f pp', ...
   std(YP(row('b_u_gap'),:)), 100*std(YP(row('b_u_gap'),:)), std(YP(row('u_gap'),:)), std(D2(11,:)));

% ---------- 6. yhat_au / eps_q ----------
rY=row('yhat_au'); rQ=row('ln_Q');
predY = T(rY,:)*Ylag;
p('');
p('=== 6. yhat_au / eps_q decomposition ===');
p('  sd(yhat_au data, fraction) = %.6f (= %.4f pp)', std(D2(1,:)), 100*std(D2(1,:)));
p('  sd(state prediction of yhat_au) = %.6f', std(predY));
p('  R(yhat_au,eps_q) = %.6f  -> a unit eps_q moves yhat_au by %.4f', R(rY,col('eps_q')), R(rY,col('eps_q')));
p('  contemporaneous loadings of the OTHER 10 control shocks on yhat_au:');
for k=1:no
    if ci(k)==col('eps_q'), continue; end
    if abs(R(rY,ci(k)))>1e-8, p('    %-12s %12.6f  (x sd_replay %.4f = %.6f)', M_.exo_names{ci(k)}, R(rY,ci(k)), std(UV(ci(k),:)), R(rY,ci(k))*std(UV(ci(k),:))); end
end
p('  implied: eps_q must absorb data - pred - other = sd %.6f', std(D2(1,:)-predY-R(rY,ci([1:no]~=find(ci==col('eps_q'))))*UV(ci([1:no]~=find(ci==col('eps_q'))),:)));
p('  UNITS CHECK: declared eps_q stderr %.6f is FRACTION class (=%0.4f pp).', sd_dec_all(col('eps_q')), 100*sd_dec_all(col('eps_q')));
p('  sd(D.yhat_au raw, before /100) = %.4f ; sd(D.pi_au raw) = %.4f (both "quarterly %%" per prepare_estimation_data.m)', std(D.yhat_au), std(D.pi_au));

% ---------- 7. exact fan variance decomposition ----------
H=12; rho_af=0.5; rP=row('pi_au'); rI=row('i_au'); rUM=row('u_meas_rep');
sd_repl = sd_dec_all; sd_repl(ci) = std(UV(ci,:),0,2);
% IRF blocks per shock
Hs=H;
vars = {'GDPg', 'URATE', 'CPI', 'CASH'};
cvar = 0.8186;      % published derived c
VD = zeros(ne, numel(vars), 3); hs=[1 4 8];
IRF = zeros(n, Hs, ne);
for k=1:ne
    x=zeros(n,1);
    for s=1:Hs, x = T*x + (s==1)*R(:,k); IRF(:,s,k)=x; end
end
p('');
p('=== 7. EXACT fan variance decomposition (analytic, replay-sd basis, c=%.4f applied) ===', cvar);
for hi=1:3
  h=hs(hi);
  p('  --- horizon T+%d ---', h);
  p('  %-12s %12s %12s %12s %12s', 'shock','GDPg var%','URATE var%','CPI var%','CASH var%');
  Vk = zeros(ne,4);
  for k=1:ne
    q  = squeeze(IRF(rQ,1:h,k)); q0=[0 q(1:end-1)];
    Vk(k,1) = sd_repl(k)^2 * sum((400*(q-q0)).^2);
    Vk(k,2) = sd_repl(k)^2 * sum(squeeze(IRF(rUM,1:h,k)).^2);
    Vk(k,3) = sd_repl(k)^2 * sum((4*squeeze(IRF(rP,1:h,k))).^2);
    Vk(k,4) = sd_repl(k)^2 * sum((4*squeeze(IRF(rI,1:h,k))).^2);
  end
  Tot=sum(Vk,1);
  [~,o]=sort(Vk(:,1),'descend');
  for j=o(1:8).'
    p('  %-12s %11.1f%% %11.1f%% %11.1f%% %11.1f%%', M_.exo_names{j}, 100*Vk(j,1)/Tot(1), 100*Vk(j,2)/Tot(2), 100*Vk(j,3)/Tot(3), 100*Vk(j,4)/Tot(4));
  end
  p('  80%% interval width implied (2*1.2816*c*sd): GDPg %.2f  URATE %.2f  CPI %.2f  CASH %.2f', ...
     2*1.2816*cvar*sqrt(Tot(1)), 2*1.2816*cvar*sqrt(Tot(2)), 2*1.2816*cvar*sqrt(Tot(3)), 2*1.2816*cvar*sqrt(Tot(4)));
  % declared basis, for contrast
  Vd=zeros(ne,4);
  for k=1:ne
    q  = squeeze(IRF(rQ,1:h,k)); q0=[0 q(1:end-1)];
    Vd(k,1) = sd_dec_all(k)^2 * sum((400*(q-q0)).^2);
    Vd(k,2) = sd_dec_all(k)^2 * sum(squeeze(IRF(rUM,1:h,k)).^2);
  end
  p('  same on the DECLARED basis: GDPg width %.2f (ratio %.2fx), URATE width %.2f (ratio %.2fx)', ...
     2*1.2816*cvar*sqrt(sum(Vd(:,1))), sqrt(Tot(1)/sum(Vd(:,1))), 2*1.2816*cvar*sqrt(sum(Vd(:,2))), sqrt(Tot(2)/sum(Vd(:,2))));
  % top URATE / CPI drivers separately
  [~,o2]=sort(Vk(:,2),'descend'); p('  top URATE drivers: %s (%.1f%%), %s (%.1f%%), %s (%.1f%%)', ...
     M_.exo_names{o2(1)},100*Vk(o2(1),2)/Tot(2), M_.exo_names{o2(2)},100*Vk(o2(2),2)/Tot(2), M_.exo_names{o2(3)},100*Vk(o2(3),2)/Tot(2));
end

% ---------- 8. baseline wildness: terminal add-factor attribution ----------
p('');
p('=== 8. baseline (add-factor decay) attribution: which shock drives the wild path? ===');
HZ=[2 3 5 7 9 13];
Yb=zeros(n,H+1); Yb(:,1)=y0; for h=2:H+1, Yb(:,h)=T*Yb(:,h-1)+R*(rho_af^(h-1))*uT; end
nb=4.1920; g_y=prm('g_y'); i_ss=prm('i_ss'); tp_ss=prm('tp_ss'); pi_ss=prm('pi_ss_au'); g_prod=prm('g_prod');
rW=row('pi_w');
URf =@(Y) nb + Y(rUM,:);
Y10f=@(Y) (i_ss+tp_ss+Y(r10,:))*4;
PIWf=@(Y) (pi_ss+g_prod+Y(rW,:))*4;
CAf =@(Y) (i_ss+Y(rI,:))*4;
GDf =@(Y) (g_y+[0 diff(Y(rQ,:))]*100)*4;
tmp=URf(Yb);  p('  full baseline URATE  : %s', sprintf('%7.2f',tmp(HZ))); ur_base_min=min(tmp(HZ));
tmp=Y10f(Yb); p('  full baseline 10y    : %s', sprintf('%7.2f',tmp(HZ))); y10_base_max=max(tmp(HZ));
tmp=PIWf(Yb); p('  full baseline pi_w   : %s', sprintf('%7.2f',tmp(HZ)));
tmp=CAf(Yb);  p('  full baseline cash   : %s', sprintf('%7.2f',tmp(HZ)));
tmp=GDf(Yb);  p('  full baseline GDPg   : %s', sprintf('%7.2f',tmp(HZ)));
p('  leave-one-out (zero that shock in uT only; y0 unchanged):');
for k=1:numel(ci)
    kk=ci(k); u2=uT; u2(kk)=0;
    Y2=zeros(n,H+1); Y2(:,1)=y0; for h=2:H+1, Y2(:,h)=T*Y2(:,h-1)+R*(rho_af^(h-1))*u2; end
    a=URf(Y2); b_=Y10f(Y2); c_=PIWf(Y2);
    p('    drop %-12s : min URATE %7.2f (base %7.2f) ; max 10y %7.2f (base %7.2f) ; min pi_w %7.2f', ...
      M_.exo_names{kk}, min(a(HZ)), ur_base_min, max(b_(HZ)), y10_base_max, min(c_(HZ)));
end
Y3=zeros(n,H+1); Y3(:,1)=y0; for h=2:H+1, Y3(:,h)=T*Y3(:,h-1); end
p('  uT=0 entirely (pure y0 projection):');
tmp=URf(Y3);  p('    URATE %s', sprintf('%7.2f',tmp(HZ)));
tmp=Y10f(Y3); p('    10y   %s', sprintf('%7.2f',tmp(HZ)));
tmp=PIWf(Y3); p('    pi_w  %s', sprintf('%7.2f',tmp(HZ)));
tmp=CAf(Y3);  p('    cash  %s', sprintf('%7.2f',tmp(HZ)));
tmp=GDf(Y3);  p('    GDPg  %s', sprintf('%7.2f',tmp(HZ)));

% ---------- 9. counterfactual observable sets ----------
p('');
p('=== 9. counterfactual observable sets (is forcing i_10y the source?) ===');
sets = { 'production(11)', 1:11; 'drop i_10y (10)', [1:8 10 11]; 'drop u_meas_rep (legacy10)', 1:10; 'drop both (9)', [1:8 10] };
for s=1:size(sets,1)
    idx=sets{s,2}; oi2=oi(idx); ci2=ci(idx); B2=R(oi2,ci2); D2b=D2(idx,:);
    yp2=zeros(n,1); UV2=zeros(ne,Tn);
    for t=1:Tn, u=B2\(D2b(:,t)-T(oi2,:)*yp2); uv=zeros(ne,1); uv(ci2)=u; yp2=T*yp2+R*uv; UV2(:,t)=uv; end
    uT2=UV2(:,Tn); y02=yp2;
    Y4=zeros(n,H+1); Y4(:,1)=y02; for h=2:H+1, Y4(:,h)=T*Y4(:,h-1)+R*(rho_af^(h-1))*uT2; end
    a=nb+Y4(rUM,:); b_=(i_ss+tp_ss+Y4(r10,:))*4;
    p('  %-28s max|state|=%8.2f  min URATE=%7.2f  max 10y=%7.2f  rcond(B)=%.2e  sd(eps_10y)=%.4f', sets{s,1}, max(abs(y02)), ...
      min(a(HZ)), max(b_(HZ)), rcond(B2), std(UV2(col('eps_10y'),:)));
end

% ---------- 10. rho_af sensitivity ----------
p('');
p('=== 10. rho_af sensitivity of the baseline (production map) ===');
for ra=[0 0.25 0.5 0.75]
    Y5=zeros(n,H+1); Y5(:,1)=y0; for h=2:H+1, Y5(:,h)=T*Y5(:,h-1)+R*(ra^(h-1))*uT; end
    a=nb+Y5(rUM,:); b_=(i_ss+tp_ss+Y5(r10,:))*4; c_=(pi_ss+g_prod+Y5(rW,:))*4; d_=(i_ss+Y5(rI,:))*4;
    p('  rho_af=%.2f : min URATE %7.2f  max 10y %7.2f  min pi_w %7.2f  max cash %7.2f', ra, ...
      min(a(HZ)), max(b_(HZ)), min(c_(HZ)), max(d_(HZ)));
end

% ---------- 11. ex-COVID replay: what would the fan look like? ----------
p('');
p('=== 11. ex-COVID replay-sd basis: fan width consequence ===');
sd_ex = sd_dec_all; sd_ex(ci) = std(UV(ci,~isCov),0,2);
for hi=1:3
  h=hs(hi); Vf=0; Vg=0; Vu=0; Vu2=0;
  for k=1:ne
    q=squeeze(IRF(rQ,1:h,k)); q0=[0 q(1:end-1)];
    Vf = Vf + sd_repl(k)^2*sum((400*(q-q0)).^2); Vg = Vg + sd_ex(k)^2*sum((400*(q-q0)).^2);
    Vu = Vu + sd_repl(k)^2*sum(squeeze(IRF(rUM,1:h,k)).^2); Vu2 = Vu2 + sd_ex(k)^2*sum(squeeze(IRF(rUM,1:h,k)).^2);
  end
  p('  T+%d: GDPg width full %.2f -> exCOVID %.2f (%.2fx) ; URATE width full %.2f -> exCOVID %.2f (%.2fx)', ...
     h, 2*1.2816*cvar*sqrt(Vf), 2*1.2816*cvar*sqrt(Vg), sqrt(Vg/Vf), 2*1.2816*cvar*sqrt(Vu), 2*1.2816*cvar*sqrt(Vu2), sqrt(Vu2/Vu));
end

fclose(fid);
disp('c_shock_diag DONE');
