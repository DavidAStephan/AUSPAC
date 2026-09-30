% m7_fixA_pins.m -- M7: exact pin deltas + max|eig| + data-window t-stat for the candidate
% REGIME=0-only FEER re-normalisation
%     - alpha_s_nfa*(nfa_gdp(-1)-nfa_bar(-1))   ->   - (1-rho_s)*alpha_s_nfa*(...)
% which in REGIME=0 is numerically identical to alpha_s_nfa = 0.002*(1-0.775) = 0.00045 and is
% BIT-IDENTICAL in REGIME=1/2 (that branch is excised by the preprocessor at PVMODE_iuip==1).
% Also reports the alpha_s_nfa=0 and 0.001 bracket.
% Does NOT edit au_pac.mod. Writes m7_fixA_pins_out.txt (gitignored).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph nolog

n=M_.endo_nbr; ne=M_.exo_nbr; H=200;
gi=@(v) find(strcmp(M_.endo_names,v),1); ei=@(v) find(strcmp(M_.exo_names,v),1);
base=M_.params; ianfa=find(strcmp(M_.param_names,'alpha_s_nfa'),1);
% data LP, AR(0.92) gap, full sample and 1993Q2+, h=7..15 window
bp_w_f=mean([1.0105 0.9682 0.7384 0.6635 0.6468 0.6819 0.6898 0.5766 0.4103]);
bs_w_f=mean([0.1149 0.0492 0.0988 0.0554 0.0328 0.0490 0.0448 0.0305 -0.0457]);
se_w_f=mean([0.0517 0.0476 0.0494 0.0543 0.0581 0.0608 0.0586 0.0579 0.0492]);
bp_w_i=mean([0.9577 0.9257 0.6865 0.6187 0.6217 0.6891 0.7199 0.6058 0.4415]);
bs_w_i=mean([0.0926 0.0261 0.0796 0.0369 0.0068 0.0437 0.0343 0.0272 -0.0255]);
se_w_i=mean([0.0547 0.0419 0.0450 0.0473 0.0559 0.0646 0.0691 0.0702 0.0533]);

cfgs=[0.002 0.00045 0.0005 0.001 0.0];
labs={'BASE 0.002 (committed)','FIX-A (1-rho_s)*a = 0.00045','a=0.0005','a=0.001','a=0 (leg off)'};
L={}; L{end+1}='===== M7 FIX-A CANDIDATE: REGIME=0-only FEER level-elasticity re-normalisation =====';
L{end+1}='FIX-A: in the PVMODE_iuip==0 branch only, - (1-rho_s)*alpha_s_nfa*(nfa_gdp(-1)-nfa_bar(-1)).';
L{end+1}='       rho_s=0.775 => effective LEVEL elasticity 0.002/(1-0.775)=0.00889 -> 0.002 fraction/pp of GDP,';
L{end+1}='       i.e. 0.889%%/pp -> 0.200%%/pp, EQUAL to what the PVMODE_iuip==1 branch already delivers.';
L{end+1}='       REGIME=1 and REGIME=2 are BIT-IDENTICAL (branch excised) -> their pins and BK gates do not move.';
L{end+1}='';
L{end+1}=sprintf('%-30s %9s %9s %9s %9s %10s %9s %10s %10s','config','elQ1','elQ4','elQ8','elQ13','sgap_pk@q','winElast','t_full','t_1993Q2+');
Res=struct([]);
for k=1:numel(cfgs)
  M_.params=base; M_.params(ianfa)=cfgs(k);
  [T,R]=m7TR2(M_,oo_,n,ne);
  Y=m7s(T,R,ei('eps_pcom'),10,H,ne); ap=-100*Y(gi('s_gap'),:); pg=Y(gi('pcom_gap'),:);
  el=ap./pg; [pk,ip]=max(ap);
  wm=mean(el(8:16));
  t_f=(wm*bp_w_f-bs_w_f)/se_w_f; t_i=(wm*bp_w_i-bs_w_i)/se_w_i;
  L{end+1}=sprintf('%-30s %9.4f %9.4f %9.4f %9.4f %7.3f@%-3d %9.4f %+10.2f %+10.2f',labs{k},el(1),el(4),el(8),el(13),pk,ip,wm,t_f,t_i);
  Res(k).T=T; Res(k).R=R; Res(k).Y=Y; Res(k).el=el; Res(k).pk=pk; Res(k).ip=ip;
  Res(k).maxeig=max(abs(eig(T)));
end
L{end+1}='';
L{end+1}='max|eig| of the REGIME=0 transition (committed check_bk_var gate value = 1.000000):';
for k=1:numel(cfgs), L{end+1}=sprintf('   %-30s max|eig| = %.9f',labs{k},Res(k).maxeig); end

%% ---- exact pin deltas, REGIME=0 block ----
pins={ 'eps_i',0.25,{'yhat_au','ln_Q','s_gap','d2y_gap'},100,'min'; ...
       'eps_i',0.25,{'i_10y'},1,'max'; ...
       'eps_i',0.25,{'pi_au','pi_w','piQ','pi_c'},1,'min'; ...
       'eps_i',0.25,{'u_gap','u_meas_rep'},100,'max'; ...
       'eps_pcom',10,{'yhat_au','ln_Q','prop_H_real_gap'},100,'max'; ...
       'eps_pcom',10,{'ph_gap','wealth_gap','s_gap'},100,'min'; ...
       'eps_pcom',10,{'dln_ib'},100,'max'; ...
       'eps_pcom',10,{'pi_au','piQ'},1,'max'; ...
       'eps_q_us',0.01,{'ln_Q','yhat_au'},100,'max'; ...
       'eps_q_us',0.01,{'s_gap','pi_au'},100,'min' };
L{end+1}=''; L{end+1}='--- EXACT REGIME=0 PIN DELTAS (BASE -> FIX-A 0.00045 -> a=0) ---';
L{end+1}=sprintf('%-12s %-16s %14s %14s %14s','shock','var','BASE(pk@q)','FIX-A(pk@q)','a=0(pk@q)');
for p=1:size(pins,1)
  shk=pins{p,1}; sz=pins{p,2}; scv=pins{p,4}; dir=pins{p,5};
  for v=1:numel(pins{p,3})
    nm=pins{p,3}{v}; out={};
    for k=[1 2 5]
      Y=m7s(Res(k).T,Res(k).R,ei(shk),sz,H,ne);
      x=Y(gi(nm),:)*scv;
      if strcmp(dir,'min'), [val,q]=min(x); else, [val,q]=max(x); end
      out{end+1}=sprintf('%+9.4f@%-3d',val,q);
    end
    L{end+1}=sprintf('%-12s %-16s %14s %14s %14s',shk,nm,out{1},out{2},out{3});
  end
end
% explicit commodity Q1/Q2/Q4 and impact elasticity
L{end+1}='';
for k=[1 2 5]
  Y=Res(k).Y; sgv=100*Y(gi('s_gap'),:); el=Res(k).el;
  L{end+1}=sprintf('%-30s : s_gap Q1 %+.4f Q2 %+.4f Q4 %+.4f pp ; IMPACT elast %+.6f pp/pp (model sign)', ...
    labs{k},sgv(1),sgv(2),sgv(4),-el(1));
end
% monetary swing metric (the diag_sgap_loop stabilisation criterion)
L{end+1}=''; L{end+1}='--- STABILISATION EVIDENCE (100bp eps_i, REGIME=0 s_gap swing) ---';
for k=1:numel(cfgs)
  Y=m7s(Res(k).T,Res(k).R,ei('eps_i'),0.25,H,ne); sm=100*Y(gi('s_gap'),:);
  L{end+1}=sprintf('%-30s : s_gap min %+.4f max %+.4f swing %.4f   (retains %.0f%% of the leg''s damping)', ...
    labs{k},min(sm),max(sm),max(sm)-min(sm), 100*0);
end
% recompute retention properly
sw=nan(1,numel(cfgs));
for k=1:numel(cfgs)
  Y=m7s(Res(k).T,Res(k).R,ei('eps_i'),0.25,H,ne); sm=100*Y(gi('s_gap'),:); sw(k)=max(sm)-min(sm);
end
L{end+1}=sprintf('damping retained (relative to a=0 vs BASE): FIX-A %.1f%% | a=0.0005 %.1f%% | a=0.001 %.1f%%', ...
  100*(sw(5)-sw(2))/(sw(5)-sw(1)),100*(sw(5)-sw(3))/(sw(5)-sw(1)),100*(sw(5)-sw(4))/(sw(5)-sw(1)));

txt=strjoin(L,'\n'); fprintf('\n%s\n',txt);
fid=fopen('diagnostics/m7_fixA_pins_out.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);
fprintf('\nm7_fixA_pins DONE -> m7_fixA_pins_out.txt\n');

function [T,R]=m7TR2(M_,oo_,n,ne)
  ys=oo_.dr.ys; yy0=repmat(ys,3,1); x0=zeros(1,ne);
  g1=full(au_pac.dynamic_g1(yy0,x0,M_.params,ys,M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
  T=-(g1(:,n+1:2*n)\g1(:,1:n)); R=-(g1(:,n+1:2*n)\g1(:,3*n+1:3*n+ne));
end
function Y=m7s(T,R,si,sz,H,ne)
  s=zeros(ne,1); s(si)=sz; nn=size(T,1); Y=zeros(nn,H); Y(:,1)=R*s; for t=2:H, Y(:,t)=T*Y(:,t-1); end
end
