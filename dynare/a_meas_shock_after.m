% a_meas_shock_after.m -- AFTER verification for the eps_u_meas measurement-shock fix.
% Compares the compiled T against the BEFORE fingerprint saved by a_meas_shock_design.m.
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "a_meas_shock_after"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
addpath('/Users/davidstephan/Documents/AUSPAC/data');
HERE='/Users/davidstephan/Documents/AUSPAC/dynare'; cd(HERE);

B4=load('a_meas_shock_TR.mat');   % T,R,ev from BEFORE

dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
rUM=row('u_meas_rep'); cUM=col('eps_u_meas'); cn=col('eps_n_nm');
sd_dec=sqrt(diag(M_.Sigma_e));
rho=forecast_cfg().rho_af; Hset=forecast_cfg().Hset_oos; H=forecast_cfg().H;
innov=@(u) std(u(2:end)-rho*u(1:end-1));
ar1=@(u) u(1:end-1).'\u(2:end).';

buf={};
buf{end+1}='=== a_meas_shock_after : AFTER verification (eps_u_meas landed) ===';
buf{end+1}=sprintf('M_.endo_nbr=%d (was %d)  M_.exo_nbr=%d (was %d)  eps_u_meas index=%d (last=%d)', ...
    n, size(B4.T,1), ne, size(B4.R,2), cUM, ne);

% ---- 5(a) T untouched? ----
dT=max(max(abs(T-B4.T)));
ev=sort(abs(eig(T)),'descend');
buf{end+1}='';
buf{end+1}='--- 5(a) SPECTRUM NEUTRALITY ---';
buf{end+1}=sprintf('max|T_after - T_before|   = %.3e   [MUST be 0 => every eigenvalue identical]', dT);
buf{end+1}=sprintf('max|eig| after=%.12f  before=%.12f  delta=%.3e', ev(1), B4.ev(1), abs(ev(1)-B4.ev(1)));
buf{end+1}=sprintf('max|sorted|eig| after - before| = %.3e ; #|eig|>=0.9999 = %d (was %d)', ...
    max(abs(ev-B4.ev)), sum(ev>=0.9999), sum(B4.ev>=0.9999));
dR=max(max(abs(R(:,1:size(B4.R,2))-B4.R)));
buf{end+1}=sprintf('max|R_after(:,1:%d) - R_before| = %.3e   [MUST be 0 => all pre-existing shock IRFs identical]', size(B4.R,2), dR);

% ---- clean-instrument checks ----
buf{end+1}='';
buf{end+1}='--- INSTRUMENT CLEANLINESS ---';
buf{end+1}=sprintf('R(u_meas_rep, eps_u_meas) = %.16g   [MUST be exactly 1 => pp/percent class]', R(rUM,cUM));
oth=R(:,cUM); oth(rUM)=0;
buf{end+1}=sprintf('max|R(other rows, eps_u_meas)| = %.3e   [MUST be 0 => leaf, no propagation]', max(abs(oth)));
buf{end+1}=sprintf('max|T(:,u_meas_rep)| = %.3e   [MUST be 0 => nothing reads u_meas_rep]', max(abs(T(:,rUM))));
buf{end+1}=sprintf('declared stderr eps_u_meas = %.6f pp ; eps_n_nm = %.6f (fraction)', sd_dec(cUM), sd_dec(cn));

% ---- 6 acceptance: replay BEFORE/AFTER ----
D=load('estimation_data.mat'); Tn=numel(D.yhat_au);
mapP=forecast_obsmap('production');
oiP=cellfun(@(v)row(v),mapP(:,1)); ciP=cellfun(@(s)col(s),mapP(:,2));
D2P=zeros(size(mapP,1),Tn);
for k=1:size(mapP,1), x=D.(mapP{k,1})(:).'; if mapP{k,3}, x=x/100; end; D2P(k,:)=x; end
[UV,~,y0]=a_meas_replay(T,R,oiP,ciP,D2P,n,ne,Tn);
buf{end+1}='';
buf{end+1}='--- 6 ACCEPTANCE: does the fix free eps_n_nm? ---';
buf{end+1}=sprintf('replay-implied sd(eps_n_nm) LEVEL = %.10f  = %.3f x declared   [BEFORE 0.092602 = 19.1x]', ...
    std(UV(cn,:)), std(UV(cn,:))/sd_dec(cn));
buf{end+1}=sprintf('replay-implied max|eps_n_nm|     = %.10f  = %.3f x declared   [BEFORE 39.3x]', ...
    max(abs(UV(cn,:))), max(abs(UV(cn,:)))/sd_dec(cn));
buf{end+1}=sprintf('replay-implied sd(eps_u_meas) LEVEL = %.4f pp = %.2f x declared', std(UV(cUM,:)), std(UV(cUM,:))/sd_dec(cUM));
buf{end+1}=sprintf('replay-implied sd(eps_u_meas) INNOV@rho=%.2f = %.4f pp = %.2f x declared', rho, innov(UV(cUM,:)), innov(UV(cUM,:))/sd_dec(cUM));
buf{end+1}=sprintf('replay-implied sd(diff eps_u_meas)  = %.4f pp   (rho=1 innovation basis)', std(diff(UV(cUM,:))));
buf{end+1}=sprintf('eps_u_meas AR(1)=%.4f  mean=%+.4f pp  max|.|=%.3f pp', ar1(UV(cUM,:)), mean(UV(cUM,:)), max(abs(UV(cUM,:))));
buf{end+1}=sprintf('replay fit residual (11 obs, jump-off) = %.3e ; max|state| = %.4f  [BEFORE 63.1905]', ...
    max(abs(y0(oiP)-D2P(:,end))), max(abs(y0)));

fid=fopen('a_meas_shock_after.txt','w'); fprintf(fid,'%s\n',buf{:}); fclose(fid);
fprintf('%s\n',buf{:});
