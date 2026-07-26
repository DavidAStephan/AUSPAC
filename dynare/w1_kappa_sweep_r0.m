% w1_kappa_sweep_r0.m -- SCRATCH (W1 wage-anchor investigation, 2026-07-26).
% REGIME=0 production pin sweep over candidate kappa_w values.
% Same analytic backward T-matrix construction as q1_kappa_w_band.m / check_bk_var.m.
% Run: matlab -sd dynare -batch "w1_kappa_sweep_r0"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
diary('w1_kappa_sweep_r0_log.txt'); diary on;
clear oo_ M_ options_;
dynare au_pac.mod -DREGIME=0 nograph nolog

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
ikw=find(strcmp(M_.param_names,'kappa_w'),1); KW0=M_.params(ikw);
rowf=@(v) find(strcmp(M_.endo_names,v),1); colf=@(s) find(strcmp(M_.exo_names,s),1);
HP=200; LAMC=0.09800361;

PINV={'yhat_au','ln_Q','s_gap','d2y_gap','u_gap','pi_au','pi_w','piQ','pi_c','i_10y'};
PX  =[1 1 1 1 1 0 0 0 0 0];   % 1 = fraction-class -> x100

X    =[0.3432 0.3432 0.2591 0.1472 0.0657 0.0654 0.0595];
KWs  =[351.7  34.32/LAMC 25.91/LAMC 14.72/LAMC 6.57/LAMC 6.54/LAMC 5.95/LAMC];
TAG  ={'BASELINE literal','X=0.3432 exact-lam','X=0.2591 u_hat unrestr', ...
       'X=0.1472 struct-uncon','X=0.0657 constr (committed)','X=0.0654 constr (curr vint)', ...
       'X=0.0595 precovid'};

fprintf('\nlambda_companion = %.8f\n', LAMC);
fprintf('%-30s %10s %10s\n','candidate','X','kappa_w');
for k=1:numel(KWs), fprintf('%-30s %10.4f %10.4f\n', TAG{k}, X(k), KWs(k)); end

fprintf('\n===== REGIME=0, 100bp eps_i, H=%d =====\n', HP);
fprintf('%-30s %9s', 'candidate','max|eig|'); fprintf('%11s',PINV{:}); fprintf('%11s\n','CPI_ye_Q4');
for k=1:numel(KWs)
    [p,me,ye] = pins_at(M_, ss, n, ne, ikw, KWs(k), rowf, colf, PINV, PX, HP);
    fprintf('%-30s %9.6f', TAG{k}, me); fprintf('%11.4f',p); fprintf('%11.4f\n', ye);
end
M_.params(ikw)=KW0;
fprintf('\n### DONE. au_pac.mod NOT modified.\n'); diary off;

function [p,maxeig,ye] = pins_at(M_, ss, n, ne, ikw, kw, rowf, colf, PINV, PX, HP)
    M_.params(ikw)=kw;
    g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
              M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    T = -(g1(:,n+1:2*n)\g1(:,1:n));  R = -(g1(:,n+1:2*n)\g1(:,3*n+1:3*n+ne));
    maxeig = max(abs(eig(T)));
    ci=colf('eps_i'); Y=zeros(n,HP); x=R(:,ci)*0.25; Y(:,1)=x;
    for h=2:HP, x=T*x; Y(:,h)=x; end
    p=nan(1,numel(PINV));
    for i=1:numel(PINV)
        v=Y(rowf(PINV{i}),:)'; if PX(i), v=100*v; end
        [~,q]=max(abs(v)); p(i)=v(q);
    end
    pa = Y(rowf('pi_au'),:)';       % percent-class %/q
    ye = sum(pa(1:4));              % first-year year-ended CPI (pp)
end
