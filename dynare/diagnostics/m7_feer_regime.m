% m7_feer_regime.m -- M7: forward-regime (REGIME=1 full-MCE, REGIME=2 HYBRID) verification of the
% NFA/FEER attribution of the medium-horizon commodity appreciation, plus an alpha_s_nfa
% counterfactual sweep reporting max|eig| against each regime's BK band.
% The PVMODE_iuip==1 branch carries NO rho_s*s_gap(-1), so the attribution is the FLOW
% decomposition (no accumulation) -- s_gap_t = sum_k flow_k(t) identically.
% Does NOT edit au_pac.mod. Writes m7_feer_regime_out.txt (gitignored).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

L={}; L{end+1}='===== M7 FORWARD-REGIME FEER ATTRIBUTION + alpha_s_nfa SWEEP =====';
L{end+1}='shock: eps_pcom scaled to 10pp impact (10/sigma_eps_pcom on oo_.irfs, the 1-s.d. objects)';
L{end+1}='sign: reported APPRECIATION-POSITIVE (= -100*s_gap); model-sign s_gap UP = depreciation';

vl={'s_gap','pcom_gap','nfa_gdp','nfa_bar','pv_i_uip','pi_au_gap','pi_us_gap','i_10y','pi_c', ...
    'ibar_us','ustp_gap','pi_us','tb_gap','inc_out_gap','x_gap','m_ne_gap','m_e_gap','pi_au','yhat_au'};

for rnum=[1 2]
  clear oo_ M_ options_;
  eval(sprintf('dynare au_pac.mod -DREGIME=%d nograph nolog',rnum));
  options_.nograph=1; options_.noprint=1; options_.irf=200;
  pix=@(v) find(strcmp(M_.param_names,v),1);
  pv=@(v) M_.params(pix(v));
  rho_s=pv('rho_s'); a_uip=pv('alpha_s_uip'); a_pi=pv('alpha_s_pi'); b_st=pv('beta_s_tot');
  a_rl=pv('alpha_s_rlong'); a_nfa0=pv('alpha_s_nfa'); th_nfa=pv('theta_nfa');
  ep=find(strcmp(M_.exo_names,'eps_pcom'),1); sig=sqrt(M_.Sigma_e(ep,ep)); sc=10/sig;
  es=find(strcmp(M_.exo_names,'eps_s'),1); sigs=sqrt(M_.Sigma_e(es,es)); scs=0.01/sigs;

  % ---- BK band, same logic as check_bk.m ----
  gp=@(s,d) local_getp(M_.param_names,M_.params,s,d);
  disc=[gp('beta_uip',0.92) gp('kappa_10',0.97) gp('beta_c',0.95) gp('beta_w',0.98)];
  if rnum==1
    b0s=[gp('b0_c',0.20) gp('b0_n',0.50) gp('b0_pQ',0.26) gp('b0_ib',0.10) gp('b0_ih',0.30) gp('b0_ibm',0.13)];
    band=max(1./(gp('beta_pac',0.98)*(1-b0s)))*(1+2e-3);
  else
    band=max(1./disc)*(1+1e-3);
  end

  base_params=M_.params;
  L{end+1}=''; L{end+1}=sprintf('================ REGIME=%d %s ================',rnum,ternstr(rnum==1,'(full-MCE)','(HYBRID)'));
  L{end+1}=sprintf('BK band (check_bk.m logic) = %.6f ; committed value = %s',band,ternstr(rnum==1,'2.216785 <= 2.221267','1.087599 <= 1.088043'));

  cfgs={ 'BASE (alpha_s_nfa=0.002)',{'alpha_s_nfa'},[0.002]; ...
         'alpha_s_nfa=0',           {'alpha_s_nfa'},[0.000]; ...
         'alpha_s_nfa=0.0005',      {'alpha_s_nfa'},[0.0005]; ...
         'alpha_s_nfa=0.001',       {'alpha_s_nfa'},[0.001]; ...
         'alpha_s_nfa=0.004',       {'alpha_s_nfa'},[0.004]; ...
         'theta_nfa=0.10',          {'theta_nfa'},[0.10]; ...
         'w_x_res=0 (kill ToT leg)',{'w_x_res'},[0.0] };
  tblhdr=sprintf('%-28s %8s %8s %8s %8s %10s %8s %9s %9s %9s','config','elQ1','elQ4','elQ8','elQ13','peak@q','pi_auQ1','max|eig|','BKpass','mon_swing');
  rows={};
  for k=1:size(cfgs,1)
    M_.params=base_params;
    for j=1:numel(cfgs{k,2}), set_param_value(cfgs{k,2}{j},cfgs{k,3}(j)); end
    ok=true;
    try
      [~,oo_,options_,M_]=stoch_simul(M_,options_,oo_,vl);
    catch ME
      ok=false; rows{end+1}=sprintf('%-28s  SOLVE_FAIL: %s',cfgs{k,1},ME.message);
    end
    if ~ok, continue; end
    ev=oo_.dr.eigval; ev=ev(isfinite(ev)); n_exp=sum(abs(ev)>1+1e-6); mx=max(abs(ev));
    bkpass=(n_exp==M_.nsfwrd) && (mx<=band);
    g=@(nm) oo_.irfs.([nm '_eps_pcom'])(:)'*sc;
    sg=g('s_gap'); pg=g('pcom_gap'); appr=-100*sg; [pk,ip]=max(appr);
    % monetary swing
    sm=oo_.irfs.s_gap_eps_i(:)'*(0.25/sqrt(M_.Sigma_e(find(strcmp(M_.exo_names,'eps_i'),1),find(strcmp(M_.exo_names,'eps_i'),1))))*100;
    rows{end+1}=sprintf('%-28s %8.4f %8.4f %8.4f %8.4f %7.3f@%-3d %8.4f %9.6f %9d %9.4f', ...
      cfgs{k,1},appr(1)/pg(1),appr(4)/pg(4),appr(8)/pg(8),appr(13)/pg(13),pk,ip, ...
      oo_.irfs.pi_au_eps_pcom(1)*sc,mx,bkpass,max(sm)-min(sm));
    % ---- flow attribution on the BASE config only ----
    if k==1
      nfa=g('nfa_gdp'); nfab=g('nfa_bar'); i10=g('i_10y'); pic=g('pi_c'); ibu=g('ibar_us');
      ust=g('ustp_gap'); pius=g('pi_us'); pvu=g('pv_i_uip'); pag=g('pi_au_gap'); pug=g('pi_us_gap');
      H=numel(sg); F=zeros(5,H);
      for t=1:H
        F(1,t)=-a_uip*pvu(t);
        F(2,t)= a_pi*(pag(t)-pug(t));
        F(3,t)=-b_st*pg(t);
        if t>1
          F(4,t)=-a_rl*(((i10(t-1))-(pic(t-1)))-((ibu(t-1)+ust(t-1))-(pius(t-1))));
          F(5,t)=-a_nfa0*(nfa(t-1)-nfab(t-1));
        end
      end
      lab={'UIP-PV','PPP','beta_s_tot','r_long','NFA/FEER'};
      L{end+1}=''; L{end+1}=sprintf('--- FLOW ATTRIBUTION (no rho_s in this branch => flows ARE the level) ---');
      L{end+1}=sprintf('%4s %10s %10s %10s %10s %10s %10s %10s %8s','q',lab{:},'SUM','actual','NFA_pct');
      for t=[1 2 4 6 8 13 16 20]
        L{end+1}=sprintf('%4d %10.4f %10.4f %10.4f %10.4f %10.4f %10.4f %10.4f %8.2f',t, ...
          -100*F(1,t),-100*F(2,t),-100*F(3,t),-100*F(4,t),-100*F(5,t),-100*sum(F(:,t)),appr(t),100*(-100*F(5,t))/appr(t));
      end
      L{end+1}=sprintf('SHARES @Q13 (pct): UIP-PV %.2f | PPP %.2f | beta_s_tot %.2f | r_long %.2f | NFA/FEER %.2f | resid %.3e', ...
        100*(-100*F(1,13))/appr(13),100*(-100*F(2,13))/appr(13),100*(-100*F(3,13))/appr(13), ...
        100*(-100*F(4,13))/appr(13),100*(-100*F(5,13))/appr(13),-100*sum(F(:,13))-appr(13));
      L{end+1}=sprintf('peak apprec %.4f pp @Q%d ; Q13 elasticity %.6f (model sign %.6f)',pk,ip,appr(13)/pg(13),-appr(13)/pg(13));
      L{end+1}=sprintf('pin cross-check: Q1 elasticity model-sign = %.6f (committed: R1 -0.018437 / R2 -0.019518)',-appr(1)/pg(1));
      % nfa_gdp decomposition
      w_x=pv('w_x'); w_xr=pv('w_x_res'); w_m=pv('w_m'); w_mne=pv('w_m_ne'); w_me=pv('w_m_e'); rvl=pv('nfa_reval');
      xg=g('x_gap'); mne=g('m_ne_gap'); me=g('m_e_gap'); io=g('inc_out_gap');
      Fn=zeros(4,H);
      for t=1:H
        Fn(1,t)=100*(-w_x*xg(t)+w_m*(w_mne*mne(t)+w_me*me(t)));
        Fn(2,t)=w_xr*w_x*pg(t); Fn(3,t)=-io(t);
        if t==1, Fn(4,t)=rvl*100*sg(t); else, Fn(4,t)=rvl*100*(sg(t)-sg(t-1)); end
      end
      Cn=zeros(4,H);
      for kk=1:4, acc=0; for t=1:H, acc=(1-th_nfa)*acc+Fn(kk,t); Cn(kk,t)=acc; end, end
      L{end+1}=sprintf('nfa_gdp decomposition @Q13 (pp GDP): tb_VOL %.4f | tb_ToT %.4f | -inc_out %.4f | FX_reval %.4f | SUM %.4f | actual %.4f', ...
        Cn(1,13),Cn(2,13),Cn(3,13),Cn(4,13),sum(Cn(:,13)),nfa(13));
    end
  end
  L{end+1}=''; L{end+1}='--- alpha_s_nfa / FEER SWEEP ---'; L{end+1}=tblhdr;
  for k=1:numel(rows), L{end+1}=rows{k}; end
  M_.params=base_params; set_param_value('alpha_s_nfa',0.002);
end

txt=strjoin(L,'\n'); fprintf('\n%s\n',txt);
fid=fopen('diagnostics/m7_feer_regime_out.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);
fprintf('\nm7_feer_regime DONE -> m7_feer_regime_out.txt\n');

function v=local_getp(pn,pvv,s,d)
  ix=find(strcmp(pn,s),1); if isempty(ix), v=d; else, v=pvv(ix); end
end
function s=ternstr(c,a,b)
  if c, s=a; else, s=b; end
end
