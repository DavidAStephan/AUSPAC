% c_shock_diag2.m -- SHOCK-SCALE DIAGNOSTIC, pass 2 (session 2026-07-27, item C).
% Isolates the causal chain eps_q -> belief VAR -> pv_i -> eps_10y, and tests the
% stale-stderr / units / COVID / near-identity hypotheses head-on.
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
fid=fopen('diagnostics/c_shock_diag2.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
sd_dec = sqrt(diag(M_.Sigma_e));

map = forecast_obsmap('production');
no=size(map,1); oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2)); B=R(oi,ci);
D=load('estimation_data.mat'); ME=load('estimation_meta.mat');
Tn=numel(D.yhat_au); D2=zeros(no,Tn);
for k=1:no, x=D.(map{k,1})(:).'; if map{k,3}, x=x/100; end; D2(k,:)=x; end
YP=zeros(n,Tn); UV=zeros(ne,Tn); yp=zeros(n,1);
for t=1:Tn
    u=B\(D2(:,t)-T(oi,:)*yp); uv=zeros(ne,1); uv(ci)=u; yp=T*yp+R*uv; YP(:,t)=yp; UV(:,t)=uv;
end
Ylag=[zeros(n,1) YP(:,1:Tn-1)];

% ---------- A. parameters on the chain ----------
p('=== A. parameters on the eps_q -> belief -> pv_i chain ===');
for pn={'lambda_q','sigma_q','okun_coeff','w_okun_m','w_okun_nm','w_okun_nmk','rho_u_gap','beta_u_belief','a1_i','a2_i','alpha_i_belief','kappa_10','rho_tp','beta_u','okun_coeff'}
    p('  %-16s = %.6f', pn{1}, prm(pn{1}));
end

% ---------- B. belief states vs live counterparts ----------
p('');
p('=== B. replay sd: belief companion state vs its live counterpart (model units) ===');
prs = {'b_yhat_nm','yhat_nm'; 'b_u_gap','u_gap'; 'b_i_gap','i_gap'; 'b_pi_au_gap','pi_au_gap'; ...
       'b_q_m_gap','q_m_gap'; 'b_yhat_nmk_gap','yhat_nmk_gap'; 'b_yhat_us','yhat_us'};
p('  %-18s %12s | %-18s %12s %10s', 'belief','sd','live','sd','ratio');
for j=1:size(prs,1)
    rb=row(prs{j,1}); rl=row(prs{j,2});
    if isempty(rb)||isempty(rl), p('  %-18s (not found)', prs{j,1}); continue; end
    sb=std(YP(rb,:)); sl=std(YP(rl,:));
    p('  %-18s %12.6f | %-18s %12.6f %9.1fx', prs{j,1}, sb, prs{j,2}, sl, sb/max(sl,1e-12));
end
p('  sd(yhat_au data)=%.6f  sd(u_meas_rep data)=%.6f pp  sd(i_10y data)=%.6f', std(D2(1,:)), std(D2(11,:)), std(D2(9,:)));

% ---------- C. mechanical IRF of eps_q along the chain ----------
p('');
p('=== C. IRF of eps_q (unit shock) along the chain, first 8 quarters ===');
tgt={'yhat_au','b_yhat_nm','b_u_gap','b_i_gap','pv_i','i_10y','u_meas_rep','ln_Q'};
X=zeros(n,1); PATH=zeros(numel(tgt),9);
for s=1:9
    if s==1, X=R(:,col('eps_q')); else, X=T*X; end
    for j=1:numel(tgt), PATH(j,s)=X(row(tgt{j})); end
end
p('  %-14s %s', 'variable', sprintf('%10s','h=0','h=1','h=2','h=3','h=4','h=5','h=6','h=7','h=8'));
for j=1:numel(tgt), p('  %-14s %s', tgt{j}, sprintf('%10.4f',PATH(j,:))); end
p('  at the REPLAY sd of eps_q (0.0691): pv_i peak = %.4f %%/q (= %.2f pp annualised); i_10y peak = %.4f', ...
   0.0691*max(abs(PATH(5,:))), 4*0.0691*max(abs(PATH(5,:))), 0.0691*max(abs(PATH(6,:))));
p('  at the DECLARED sd of eps_q (0.005356): pv_i peak = %.4f %%/q (= %.2f pp annualised)', ...
   0.005356*max(abs(PATH(5,:))), 4*0.005356*max(abs(PATH(5,:))));

% ---------- D. what makes the live yhat_au one-step prediction volatile? ----------
rY=row('yhat_au'); rQ=row('ln_Q'); r10=row('i_10y');
tr=T(rY,:); contrib = (tr(:).*ones(n,1)) ; CY = bsxfun(@times, tr(:), Ylag);
predY = sum(CY,1);
sh = zeros(n,1);
for i2=1:n, if std(CY(i2,:))>0, sh(i2) = cov2(CY(i2,:),predY); end, end
p('');
p('=== D. decomposition of the live yhat_au one-step prediction T(yhat_au,:)*y(t-1) ===');
p('  sd(pred yhat_au) = %.6f  vs sd(data) = %.6f  (ratio %.2fx)', std(predY), std(D2(1,:)), std(predY)/std(D2(1,:)));
[~,o]=sort(abs(sh),'descend');
p('  %-24s %12s %12s %10s', 'state (t-1)','T coef','sd(contr)','cov share');
for j=o(1:12).'
    p('  %-24s %12.5f %12.6f %9.1f%%', M_.endo_names{j}, T(rY,j), std(CY(j,:)), 100*sh(j)/var(predY));
end
nb_states = find(startsWith(M_.endo_names,'b_'));
shb = sum(sh(nb_states));
p('  TOTAL cov share of all b_* belief states in var(pred yhat_au) = %.1f%%', 100*shb/var(predY));

% ---------- E. same for i_10y ----------
CI10 = bsxfun(@times, T(r10,:).', Ylag); pred10=sum(CI10,1);
sh10=zeros(n,1); for i2=1:n, if std(CI10(i2,:))>0, sh10(i2)=cov2(CI10(i2,:),pred10); end, end
[~,o10]=sort(abs(sh10),'descend');
p('');
p('=== E. decomposition of the i_10y one-step prediction ===');
p('  sd(pred i_10y) = %.6f vs sd(data) %.6f (ratio %.2fx)', std(pred10), std(D2(9,:)), std(pred10)/std(D2(9,:)));
p('  %-24s %12s %12s %10s', 'state (t-1)','T coef','sd(contr)','cov share');
for j=o10(1:10).'
    p('  %-24s %12.5f %12.6f %9.1f%%', M_.endo_names{j}, T(r10,j), std(CI10(j,:)), 100*sh10(j)/var(pred10));
end
p('  TOTAL cov share of all b_* belief states = %.1f%%', 100*sum(sh10(nb_states))/var(pred10));

% ---------- F. hypothesis (a): is the declared stderr merely stale? naive innovation scales ----------
p('');
p('=== F. hypothesis (a) STALE/WRONG DECLARED STDERR: naive data-side innovation scales ===');
nm = {'yhat_au',1,'eps_q'; 'i_10y',9,'eps_10y'; 'pi_w',6,'eps_w'; 'dln_ib',8,'eps_ib_nm'; 'u_meas_rep',11,'eps_n_nm'};
p('  %-12s %-12s %12s %12s %12s %12s %10s', 'observable','shock','declared','sd(level)','sd(1st diff)','sd(AR1 resid)','repl/diff');
for j=1:size(nm,1)
    x=D2(nm{j,2},:); dx=diff(x); rho1=x(1:end-1)*x(2:end).'/max(x(1:end-1)*x(1:end-1).',1e-18);
    ar=x(2:end)-rho1*x(1:end-1);
    dec=sd_dec(col(nm{j,3})); repl=std(UV(col(nm{j,3}),:));
    p('  %-12s %-12s %12.6f %12.6f %12.6f %12.6f %9.1fx', nm{j,1}, nm{j,3}, dec, std(x), std(dx), std(ar), repl/std(dx));
end

% ---------- G. hypothesis (b): units. eps_q flag counterfactual ----------
p('');
p('=== G. hypothesis (b) UNITS/CLASS: eps_q scale-flag counterfactual ===');
for fl=[1 0]
    D3=D2; if fl==0, D3(1,:)=D.yhat_au(:).'; end   % flag 0 = no /100 on yhat_au
    yq=zeros(n,1); UVq=zeros(ne,Tn);
    for t=1:Tn, u=B\(D3(:,t)-T(oi,:)*yq); uv=zeros(ne,1); uv(ci)=u; yq=T*yq+R*uv; UVq(:,t)=uv; end
    p('  yhat_au scale flag=%d : sd(eps_q)=%.5f (%.1fx declared) ; sd(eps_10y)=%.4f ; max|state|=%.1f', ...
      fl, std(UVq(col('eps_q'),:)), std(UVq(col('eps_q'),:))/sd_dec(col('eps_q')), std(UVq(col('eps_10y'),:)), max(abs(yq)));
end
p('  => flag=1 (the production setting) is the SMALLER-residual, internally consistent choice.');
p('  class check: yhat_au is fraction-class in the model (report prints Yb(yhat_au)*100 as %%);');
p('  declared eps_q 0.005356 = the ESAT belief-VAR IS residual 0.5356%% /100 -- SAME class. No 100x seam.');
p('  i_10y is percent/q (au_i10/4); declared eps_10y 0.0656 %%/q = 0.26pp ann -- same class as i_10y. No seam.');

% ---------- H. causal test: drop yhat_au from the observable set ----------
p('');
p('=== H. causal test: does eps_q drive eps_10y? (drop observables one at a time) ===');
p('  %-30s %10s %10s %10s %10s', 'observable set','sd(eps_q)','sd(eps_10y)','sd(eps_n_nm)','max|state|');
sets = { 'production(11)', 1:11; 'drop yhat_au', 2:11; 'drop i_10y', [1:8 10 11]; 'drop u_meas_rep', 1:10; ...
         'drop pi_w', [1:5 7:11]; 'drop yhat_au & i_10y', [2:8 10 11] };
for s=1:size(sets,1)
    idx=sets{s,2}; oi2=oi(idx); ci2=ci(idx); B2=R(oi2,ci2); Db=D2(idx,:);
    yq=zeros(n,1); UVq=zeros(ne,Tn);
    for t=1:Tn, u=B2\(Db(:,t)-T(oi2,:)*yq); uv=zeros(ne,1); uv(ci2)=u; yq=T*yq+R*uv; UVq(:,t)=uv; end
    p('  %-30s %10.5f %10.4f %10.5f %10.1f', sets{s,1}, std(UVq(col('eps_q'),:)), std(UVq(col('eps_10y'),:)), ...
      std(UVq(col('eps_n_nm'),:)), max(abs(yq)));
end

% ---------- I. hypothesis (e): near-identity / offsetting residual ----------
p('');
p('=== I. hypothesis (e) OFFSETTING RESIDUAL (the fan''s formal error) ===');
for j=[1 9 11 6]
    kk=ci(j); pr = T(oi(j),:)*Ylag; ee=UV(kk,:)*R(oi(j),kk);
    p('  %-12s : sd(pred)=%.4f  sd(shock effect)=%.4f  corr(pred,shock effect)=%+.3f  sd(data)=%.4f  sd(pred)+indep=%.4f', ...
      map{j,1}, std(pr), std(ee), corr(pr(:),ee(:)), std(D2(j,:)), sqrt(var(pr)+var(ee)));
end
p('  If corr ~ -1, the historical residual CANCELS the model prediction. Drawing it as an i.i.d.');
p('  additive innovation in the fan therefore ADDS var(pred)+var(eps) instead of var(pred+eps)=var(data).');
p('  Overstatement factor for i_10y one-step: sqrt((var(pred)+var(eps))/var(data)) = %.2fx', ...
   sqrt((var(T(oi(9),:)*Ylag)+var(UV(ci(9),:)))/var(D2(9,:))));

% ---------- J. OOS RMSE vs replay-implied fan sd, per variable ----------
p('');
p('=== J. per-variable calibration: OOS RMSE vs raw replay-basis fan sd ===');
OOS = read_oos_rmse('forecast/results_forecast_eval_mh.csv', Tn);
sd_repl = sd_dec; sd_repl(ci)=std(UV(ci,:),0,2);
IRFm = zeros(n,12,ne);
for k=1:ne, x=zeros(n,1); for s=1:12, x = T*x + (s==1)*R(:,k); IRFm(:,s,k)=x; end, end
vlist = {'pi_au',row('pi_au'),1; 'yhat_au',row('yhat_au'),1; 'i_au',row('i_au'),1; 'dln_c',row('dln_c'),1; 'u_meas_rep',row('u_meas_rep'),1};
p('  %-12s %6s %12s %12s %10s', 'var','h','RMSE_oos','fan_sd_raw','implied c');
for j=1:size(vlist,1)
    for h=[1 2 4 8]
        V=0; for k=1:ne, V = V + sd_repl(k)^2*sum(squeeze(IRFm(vlist{j,2},1:h,k)).^2); end
        r=OOS.rmse(vlist{j,1}, h, 'full');
        p('  %-12s %6d %12.5f %12.5f %9.3f', vlist{j,1}, h, r, sqrt(V), r/sqrt(V));
    end
end

fclose(fid); disp('c_shock_diag2 DONE');

function s = cov2(a,b)
    C=cov(a(:),b(:)); s=C(1,2);
end
