% m7_model_vs_data.m -- M7: FORMAL test of the model's horizon-h commodity->RER elasticity
% against the in-repo local projection (data/pac_blocks/m7_rer_horizon_lp_out.txt).
%
% Object compared: elast_h = (RER appreciation response at h) / (commodity-gap response at h),
% measured along the SAME shock's path in each case. This neutralises the model-vs-data difference
% in commodity-price persistence, which a raw IRF comparison would confound.
%
% Test: model-implied LP coefficient  b_s^model(h) = elast_h^model * b_pcom^data(h)
%       t_h = ( b_s^model(h) - b_s^data(h) ) / HACse( b_s^data(h) )
% i.e. "does the data's own HAC standard error reject the model's medium-horizon elasticity?"
% Conservative: it charges the model no uncertainty of its own, and treats b_pcom^data as known.
%
% Does NOT edit au_pac.mod. Writes m7_model_vs_data_out.txt (gitignored).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

% ---- LP data, AR(0.92)-accumulator gap construction, from m7_rer_horizon_lp_out.txt ----
h_d      = 0:16;
% full sample
bs_f  = [0.2030 0.1947 0.0385 0.0103 -0.0028 0.0385 0.1042 0.1149 0.0492 0.0988 0.0554 0.0328 0.0490 0.0448 0.0305 -0.0457 -0.0328];
ses_f = [0.0799 0.0761 0.0783 0.1087  0.0974 0.0661 0.0608 0.0517 0.0476 0.0494 0.0543 0.0581 0.0608 0.0586 0.0579  0.0492  0.0516];
bp_f  = [1.0076 1.5270 1.5793 1.5241  1.4987 1.3422 1.1344 1.0105 0.9682 0.7384 0.6635 0.6468 0.6819 0.6898 0.5766  0.4103  0.3287];
% 1993Q2+ (inflation-targeting window)
bs_i  = [0.1838 0.1928 0.0366 -0.0195 -0.0150 0.0300 0.0465 0.0926 0.0261 0.0796 0.0369 0.0068 0.0437 0.0343 0.0272 -0.0255 0.0067];
ses_i = [0.0835 0.0845 0.0760  0.1085  0.0992 0.0700 0.0545 0.0547 0.0419 0.0450 0.0473 0.0559 0.0646 0.0691 0.0702  0.0533 0.0546];
bp_i  = [1.0070 1.5318 1.5726  1.5058  1.4650 1.3014 1.0682 0.9577 0.9257 0.6865 0.6187 0.6217 0.6891 0.7199 0.6058  0.4415 0.3634];

L={}; L{end+1}='===== M7: MODEL vs DATA, horizon-h commodity->RER elasticity (appreciation-positive) =====';
L{end+1}='data = LP on the AU-exogenous US$ commodity surprise (GRCPAIUSD), RBA F11 TWI, HAC-NW L=h+4';
L{end+1}='pcom_gap construction = AR(0.92) accumulator (the register 4.3 comparator construction)';
L{end+1}='model quarter Q(k) == LP horizon h = k-1';

E=struct();
for rnum=[0 1 2]
  clear oo_ M_ options_;
  eval(sprintf('dynare au_pac.mod -DREGIME=%d nograph nolog',rnum));
  options_.nograph=1; options_.noprint=1; options_.irf=200;
  ep=find(strcmp(M_.exo_names,'eps_pcom'),1); sig=sqrt(M_.Sigma_e(ep,ep)); sc=10/sig;
  [~,oo_,options_,M_]=stoch_simul(M_,options_,oo_,{'s_gap','pcom_gap'});
  sg=oo_.irfs.s_gap_eps_pcom(:)'*sc; pg=oo_.irfs.pcom_gap_eps_pcom(:)'*sc;
  el=(-100*sg)./pg;
  E.(sprintf('r%d',rnum))=el;
  ev=oo_.dr.eigval; ev=ev(isfinite(ev));
  L{end+1}=sprintf('REGIME=%d compiled; max|eig|=%.6f ; Q1 elast (model sign) %.6f',rnum,max(abs(ev)),-el(1));
end

for w=1:2
  if w==1, bs=bs_f; ses=ses_f; bp=bp_f; nm='full sample (n=176)';
  else,    bs=bs_i; ses=ses_i; bp=bp_i; nm='1993Q2+ inflation-targeting window'; end
  L{end+1}=''; L{end+1}=sprintf('--------- %s ---------',nm);
  L{end+1}=sprintf('%3s %4s | %9s %9s %9s | %9s %9s %9s | %8s %8s %8s','h','Q','el_R0','el_MCE','el_HYB','bs_data','HACse','bs_R0','t_R0','t_MCE','t_HYB');
  for j=1:numel(h_d)
    h=h_d(j); k=h+1;
    e0=E.r0(k); e1=E.r1(k); e2=E.r2(k);
    m0=e0*bp(j); m1=e1*bp(j); m2=e2*bp(j);
    L{end+1}=sprintf('%3d %4d | %9.4f %9.4f %9.4f | %+9.4f %9.4f %+9.4f | %+8.2f %+8.2f %+8.2f', ...
      h,k,e0,e1,e2,bs(j),ses(j),m0,(m0-bs(j))/ses(j),(m1-bs(j))/ses(j),(m2-bs(j))/ses(j));
  end
  % window averages, h=7..15 == Q8..Q16
  wsel=(h_d>=7 & h_d<=15); ks=find(wsel);
  mb=mean(bs(wsel)); mp=mean(bp(wsel));
  % effective se of the window mean: HAC-consistent conservative bound = mean of the individual se
  % (the h-overlapping LP residuals are near-perfectly correlated across adjacent h, so averaging
  %  buys essentially NO precision; using the mean se, not se/sqrt(9), is the honest bound)
  mse=mean(ses(wsel));
  e0w=mean(E.r0(ks)); e1w=mean(E.r1(ks)); e2w=mean(E.r2(ks));
  L{end+1}=sprintf('WINDOW Q8..Q16 (h=7..15): data elast = %.4f (mean b_s %.4f / mean b_pcom %.4f, mean HACse %.4f)',mb/mp,mb,mp,mse);
  L{end+1}=sprintf('   model mean elast: REGIME=0 %.4f (%.1fx data) | full-MCE %.4f (%.1fx) | HYBRID %.4f (%.1fx)', ...
      e0w,e0w/(mb/mp),e1w,e1w/(mb/mp),e2w,e2w/(mb/mp));
  L{end+1}=sprintf('   model-implied mean b_s: R0 %.4f (t=%+.2f) | MCE %.4f (t=%+.2f) | HYB %.4f (t=%+.2f)  vs data %.4f', ...
      e0w*mp,(e0w*mp-mb)/mse,e1w*mp,(e1w*mp-mb)/mse,e2w*mp,(e2w*mp-mb)/mse,mb);
end

L{end+1}='';
L{end+1}='Reference anchors, all appreciation-positive, all already in the repo:';
L{end+1}='  theta_rer_com = 0.1072 = ESTIMATED ln TWI ~ ln pcom cointegrating LEVELS elasticity (t=6.74)';
L{end+1}='  register 4.3 comparator 0.0624 = s_gap_proxy ~ pcom_gap contemporaneous (t=3.10, DW=0.49)';
L{end+1}='A PERMANENT commodity shift moves the RER 0.107; a TRANSITORY one must move it LESS at every';
L{end+1}='horizon. REGIME=0 delivers 0.855 at Q13 = 8.0x the model''s own permanent elasticity.';

txt=strjoin(L,'\n'); fprintf('\n%s\n',txt);
fid=fopen('diagnostics/m7_model_vs_data_out.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);
fprintf('\nm7_model_vs_data DONE -> m7_model_vs_data_out.txt\n');
