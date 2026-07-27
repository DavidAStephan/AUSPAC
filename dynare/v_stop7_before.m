% v_stop7_before.m -- VERIFIER's independent BEFORE/AFTER STOP-7 reconstruction.
% Emulates the PRE-FIX device exactly on the CURRENT compiled (T,R):
%   * u_meas_rep controlled by eps_n_nm (the old forecast_obsmap('production') map)
%   * OOS RMSE read from the COMMITTED results_forecast_eval_mh.csv (git HEAD 21cbf1b)
% The emulation is exact because T and R(:,1:92) are bit-identical pre/post (v_final_verify V1/V2).
% Then re-reports AFTER (eps_u_meas + regenerated csv) in the same run for a like-for-like table.
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "v_stop7_before"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/dynare'; cd(HERE);
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
T=-(J0\Jm1); R=-(J0\Jexo);
row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
CFGF=forecast_cfg(); rho=CFGF.rho_af; H=CFGF.H; Hset=CFGF.Hset_oos;
D=load('estimation_data.mat'); Tn=numel(D.yhat_au);
rUM=row('u_meas_rep');
kv={'pi_au','yhat_au','i_au','dln_c','u_meas_rep'}; rc=cellfun(@(v)row(v),kv);
CSV_BEFORE='/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/c8eb04f8-b7df-4c4a-b179-c1fdde59ab8c/scratchpad/oos_before.csv';

arms = { 'BEFORE (eps_n_nm + committed csv)', 'eps_n_nm',  CSV_BEFORE ; ...
         'AFTER  (eps_u_meas + new csv)',     'eps_u_meas','results_forecast_eval_mh.csv' };

fprintf('\n########## V_STOP7_BEFORE_AFTER ##########\n');
for a=1:2
  map=forecast_obsmap('production'); map{end,2}=arms{a,2};
  no=size(map,1); oi=cellfun(@(v)row(v),map(:,1)); ci=cellfun(@(s)col(s),map(:,2));
  D2=zeros(no,Tn); for k=1:no, x=D.(map{k,1})(:).'; if map{k,3}, x=x/100; end; D2(k,:)=x; end
  [UV,~,y0]=a_meas_replay(T,R,oi,ci,D2,n,ne,Tn); uT=UV(:,end);
  sd_af=forecast_shock_scale('replay_af',UV,ci,M_);
  if a==1
      % EMULATION CORRECTION (verifier): in the true PRE-FIX model eps_u_meas did not exist. On the
      % ne=93 model it is UNCONTROLLED and forecast_fan_var gives every uncontrolled shock its .mod
      % declared stderr, so it would add exactly sigma^2 = 0.6569^2 to Var(u_meas_rep) at every h
      % (once only -- u_meas_rep is a leaf, so T kills the term thereafter). Zero it to reproduce
      % the genuine ne=92 pre-fix fan.
      sd_af(col('eps_u_meas'))=0;
  end
  [~,V]=forecast_fan_var(T,R,ci,sd_af,rho,H);
  OOS=read_oos_rmse(arms{a,3},Tn);
  cells=zeros(5,4);
  for j=1:5, for hi=1:4, h=Hset(hi); cells(j,hi)=OOS.rmse(kv{j},h,'full')/sqrt(V{h}(rc(j),rc(j))); end, end
  c_v=median(cells,2);
  nmv={'CPI inflation','Cash rate','Unemployment rate'}; pidx=[1 3 5];
  fprintf('\n--- %s ---\n', arms{a,1});
  fprintf('replay-implied sd(eps_n_nm) = %.6f (%.2fx declared %.6f)\n', ...
      std(UV(col('eps_n_nm'),:)), std(UV(col('eps_n_nm'),:))/sqrt(M_.Sigma_e(col('eps_n_nm'),col('eps_n_nm'))), ...
      sqrt(M_.Sigma_e(col('eps_n_nm'),col('eps_n_nm'))));
  fprintf('OOS RMSE u_meas_rep h=1/2/4/8 : %.4f %.4f %.4f %.4f\n', arrayfun(@(h)OOS.rmse('u_meas_rep',h,'full'),Hset));
  fprintf('analytic sd u_meas_rep        : %.4f %.4f %.4f %.4f\n', arrayfun(@(h)sqrt(V{h}(rUM,rUM)),Hset));
  fprintf('c_u = %.4f\n', c_v(5));
  for kk=1:3
     r=c_v(pidx(kk))./cells(pidx(kk),:);
     f=any(r<0.67|r>1.50);
     if f, vv='FAIL'; else, vv='PASS'; end
     fprintf('  %-20s %5.2f %5.2f %5.2f %5.2f   %s\n', nmv{kk}, r, vv);
  end
end
fprintf('\nBAND = [0.67, 1.50] at h = 1/2/4/8.\n');
fprintf('########## END V_STOP7_BEFORE_AFTER ##########\n');
