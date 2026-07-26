% q1_kappa_w_fp2.m -- SCRATCH / UNTRACKED. Fixed point kw = 34.32/lambda_model(kw) under
% alternative shock sets, to show the repin target is shock-mix dependent (and sign-flipping).
% Run: matlab -sd dynare -batch "q1_kappa_w_fp2"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
diary('q1_kappa_w_fp2_log.txt'); diary on;
clear oo_ M_ options_; dynare au_pac.mod -DREGIME=0 nograph nolog
n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
ikw=find(strcmp(M_.param_names,'kappa_w'),1); KW0=M_.params(ikw);
S=M_.Sigma_e; rowf=@(v) find(strcmp(M_.endo_names,v),1); colf=@(s) find(strcmp(M_.exo_names,s),1);
ipv=rowf('pv_u_gap'); iu=rowf('u_gap'); HL=800; TGT=34.32;
M6={'eps_q','eps_q_m','eps_q_dw','eps_q_us','eps_i','eps_pi'};
SETS={M6,[M6 {'eps_w'}],{'eps_i'},{'eps_q'},[M6 {'eps_w','eps_ustar'}]};
NMS={'MATCH6','MATCH6+eps_w','eps_i only','eps_q only','MATCH6+eps_w+eps_ustar'};
fprintf('\n%-26s %12s %12s %14s %12s\n','shock set','lam@351.7','kw*lam@351.7','kw* (fixed pt)','%% vs 351.7');
for s=1:numel(SETS)
  SH=SETS{s};
  if ~all(cellfun(@(z) ~isempty(colf(z)), SH)), fprintf('%-26s  (shock absent, skipped)\n', NMS{s}); continue; end
  l0=lamf(M_,ss,n,ne,ikw,KW0,S,SH,HL,ipv,iu,colf);
  kw=KW0;
  for it=1:40
    l=lamf(M_,ss,n,ne,ikw,kw,S,SH,HL,ipv,iu,colf);
    kwn=TGT/l; if abs(kwn-kw)<1e-7*max(1,abs(kw)), kw=kwn; break; end
    kw=kw+0.6*(kwn-kw);   % damped, the eps_w sets converge slowly
  end
  fprintf('%-26s %12.6f %12.4f %14.4f %11.2f%%\n', NMS{s}, l0, KW0*l0, kw, 100*(kw-KW0)/KW0);
end
M_.params(ikw)=KW0; fprintf('\n### DONE. au_pac.mod NOT modified.\n'); diary off;

function l=lamf(M_,ss,n,ne,ikw,kw,S,SH,HL,ipv,iu,colf)
  M_.params(ikw)=kw;
  g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss, ...
      M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
  T=-(g1(:,n+1:2*n)\g1(:,1:n)); R=-(g1(:,n+1:2*n)\g1(:,3*n+1:3*n+ne));
  C=0;V=0;
  for m=1:numel(SH)
    cj=colf(SH{m}); sj=sqrt(S(cj,cj)); x=R(:,cj)*sj;
    pu=zeros(HL,1); uu=zeros(HL,1); pu(1)=x(ipv); uu(1)=x(iu);
    for h=2:HL, x=T*x; pu(h)=x(ipv); uu(h)=x(iu); end
    C=C+pu'*uu; V=V+uu'*uu;
  end
  l=C/V;
end
