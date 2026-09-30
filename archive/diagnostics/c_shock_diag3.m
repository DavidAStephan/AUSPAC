% c_shock_diag3.m -- SHOCK-SCALE DIAGNOSTIC, pass 3: state drift, residual stationarity,
% and an EXTERNAL yardstick for the published GDP-growth fan.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/archive'; cd(HERE);
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
T=-(g1(:,n+1:2*n)\g1(:,1:n)); R=-(g1(:,n+1:2*n)\g1(:,3*n+1:3*n+ne));
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
prm=@(p) M_.params(strcmp(M_.param_names,p));
fid=fopen('diagnostics/c_shock_diag3.txt','w');
p=@(varargin) fprintf(fid,'%s\n',sprintf(varargin{:}))+fprintf('%s\n',sprintf(varargin{:}));
sd_dec=sqrt(diag(M_.Sigma_e));
map=forecast_obsmap('production'); no=size(map,1);
oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2)); B=R(oi,ci);
D=load('estimation_data.mat'); ME=load('estimation_meta.mat');
Tn=numel(D.yhat_au); D2=zeros(no,Tn);
for k=1:no, x=D.(map{k,1})(:).'; if map{k,3}, x=x/100; end; D2(k,:)=x; end
dts=ME.meta.sample_start+calquarters(0:Tn-1);
YP=zeros(n,Tn); UV=zeros(ne,Tn); yp=zeros(n,1);
for t=1:Tn
    u=B\(D2(:,t)-T(oi,:)*yp); uv=zeros(ne,1); uv(ci)=u; yp=T*yp+R*uv; YP(:,t)=yp; UV(:,t)=uv;
end

% ---- A. eigenvalue structure and state drift ----
ev=eig(T); ev=sort(abs(ev),'descend');
p('=== A. eigenvalues of T (REGIME=0) and replay state drift ===');
p('  top 10 |eig(T)| : %s', sprintf('%.6f ', ev(1:10)));
p('  count |eig| >= 0.9999 : %d ; >= 0.99 : %d ; >= 0.95 : %d', sum(ev>=0.9999), sum(ev>=0.99), sum(ev>=0.95));
[sy,oy]=sort(abs(YP(:,Tn)),'descend');
p('  largest |state| at the jump-off (max|state|=%.2f):', max(abs(YP(:,Tn))));
for j=1:12, p('    %-26s y0=%10.3f  sd_replay=%9.3f  |y0|/sd=%6.2f', M_.endo_names{oy(j)}, YP(oy(j),Tn), std(YP(oy(j),:)), abs(YP(oy(j),Tn))/max(std(YP(oy(j),:)),1e-12)); end
% drift test: regress each big state on a linear trend
p('  trend R^2 of the top states over the replay (1 = pure drift):');
tt=(1:Tn).'; Xtr=[ones(Tn,1) tt];
for j=1:8
    yv=YP(oy(j),:).'; bh=Xtr\yv; r2=1-sum((yv-Xtr*bh).^2)/max(sum((yv-mean(yv)).^2),1e-18);
    p('    %-26s trend R^2 = %.3f ; slope = %+.4f /q', M_.endo_names{oy(j)}, r2, bh(2));
end

% ---- B. are the replay residuals stationary innovations, or drifting? ----
p('');
p('=== B. residual stationarity: is the replay-implied shock an INNOVATION or a drifting construct? ===');
p('  %-12s %10s %10s %10s %10s %10s %10s', 'shock','sd 1st3rd','sd 2nd3rd','sd 3rd3rd','AR(1) rho','LB(4) p~','trendR2');
i1=1:44; i2=45:88; i3=89:Tn;
for k=1:numel(ci)
    kk=ci(k); u=UV(kk,:).';
    r1=(u(1:end-1)\u(2:end));
    bh=Xtr\u; r2=1-sum((u-Xtr*bh).^2)/max(sum((u-mean(u)).^2),1e-18);
    % Ljung-Box-ish: sum of squared first 4 autocorrelations x T
    ac=zeros(4,1); um=u-mean(u);
    for L=1:4, ac(L)=(um(1:end-L).'*um(1+L:end))/(um.'*um); end
    Q=Tn*(Tn+2)*sum((ac.^2)./(Tn-(1:4).'));
    p('  %-12s %10.4f %10.4f %10.4f %10.3f %10.1f %10.3f', M_.exo_names{kk}, std(u(i1)), std(u(i2)), std(u(i3)), r1, Q, r2);
end
p('  (LB(4) column is the Q statistic; chi2(4) 5%% critical value = 9.49 -- Q above that means the');
p('   "shock" is serially correlated, i.e. NOT an innovation.)');

% ---- C. external yardstick for the GDP-growth fan ----
p('');
p('=== C. external yardstick for the published GDP-growth fan ===');
fn='/Users/davidstephan/Documents/AUSPAC/data/dataset_estimation_vintage.csv';
if ~isfile(fn), fn='/Users/davidstephan/Documents/AUSPAC/data/extended_dataset.csv'; end
Tb=readtable(fn); vn=Tb.Properties.VariableNames;
cand=vn(contains(lower(vn),'gdp') | strcmpi(vn,'au_y') | contains(lower(vn),'ygap'));
p('  candidate GDP columns in %s: %s', fn, strjoin(cand,', '));
gcol='';
for c={'au_gdp','au_gdp_r','au_y','gdp_r','au_rgdp'}
    if any(strcmpi(vn,c{1})), gcol=vn{find(strcmpi(vn,c{1}),1)}; break; end
end
if ~isempty(gcol)
    y=Tb.(gcol); y=y(~isnan(y)); g=400*diff(log(y));
    p('  realised annualised q/q real GDP growth (%s, %d obs): sd = %.2f pp ; ex-|g|>15 sd = %.2f pp ; range %.1f..%.1f', ...
      gcol, numel(g), std(g), std(g(abs(g)<15)), min(g), max(g));
    p('  implied realised 80%% interval width (2*1.2816*sd) = %.2f pp (full) / %.2f pp (ex-COVID-size outliers)', ...
      2*1.2816*std(g), 2*1.2816*std(g(abs(g)<15)));
else
    p('  no real-GDP level column found -- yardstick not computed here.');
end
p('  PUBLISHED fan width at T+1 = 17.66 - (-15.38) = 33.04 pp.');

% ---- D. per-variable calibration: what the fan would look like ----
p('');
p('=== D. what a PER-VARIABLE calibration would publish (replay-sd basis) ===');
OOS=read_oos_rmse('forecast/results_forecast_eval_mh.csv',Tn);
sd_repl=sd_dec; sd_repl(ci)=std(UV(ci,:),0,2);
IRFm=zeros(n,12,ne); for k=1:ne, x=zeros(n,1); for s=1:12, x=T*x+(s==1)*R(:,k); IRFm(:,s,k)=x; end, end
rQ=row('ln_Q'); rUM=row('u_meas_rep'); rP=row('pi_au'); rI=row('i_au');
for h=[1 4 8]
    Vu=0; Vg=0; Vp=0;
    for k=1:ne
        Vu=Vu+sd_repl(k)^2*sum(squeeze(IRFm(rUM,1:h,k)).^2);
        q=squeeze(IRFm(rQ,1:h,k)); q0=[0 q(1:end-1)];
        Vg=Vg+sd_repl(k)^2*sum((400*(q-q0)).^2);
        Vp=Vp+sd_repl(k)^2*sum((4*squeeze(IRFm(rP,1:h,k))).^2);
    end
    cu=OOS.rmse('u_meas_rep',h,'full')/sqrt(Vu); cp=OOS.rmse('pi_au',h,'full')/(sqrt(Vp)/4);
    p('  T+%d : URATE own-c = %.3f -> width %.2f pp (published c=0.8186 gives %.2f, OOS yardstick %.2f)', ...
      h, cu, 2*1.2816*cu*sqrt(Vu), 2*1.2816*0.8186*sqrt(Vu), 2*1.2816*OOS.rmse('u_meas_rep',h,'full'));
    p('        CPI   own-c = %.3f -> width %.2f pp (published gives %.2f, OOS yardstick %.2f)', ...
      cp, 2*1.2816*cp*sqrt(Vp), 2*1.2816*0.8186*sqrt(Vp), 2*1.2816*4*OOS.rmse('pi_au',h,'full'));
    p('        GDPg  no OOS row exists -> published width %.2f pp, UNCALIBRATED', 2*1.2816*0.8186*sqrt(Vg));
end

% ---- E. pins that read Sigma_e: which move if a stderr is re-declared? ----
p('');
p('=== E. pin-cascade audit: which published pins depend on M_.Sigma_e? ===');
p('  eps_i declared stderr = %.6f ; pins use ABSOLUTE 0.25/q target -> scale factor %.6f (invariant)', ...
   sd_dec(col('eps_i')), 0.25/sd_dec(col('eps_i')));
p('  eps_pcom declared stderr = %.6f ; pins use ABSOLUTE 10 target -> scale %.6f (invariant)', ...
   sd_dec(col('eps_pcom')), 10/sd_dec(col('eps_pcom')));
p('  eps_lambdaN_LR declared stderr = %.6f ; pinned at 1 s.d. -> NOT invariant', sd_dec(col('eps_lambdaN_LR')));
for s={'eps_10y','eps_q','eps_w','eps_n_nm','eps_ib_nm'}
    p('  %-14s declared %.6f : appears in any 1-s.d.-scaled pin? (grep-verified separately)', s{1}, sd_dec(col(s{1})));
end
fclose(fid); disp('c_shock_diag3 DONE');
