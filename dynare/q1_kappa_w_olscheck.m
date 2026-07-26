% q1_kappa_w_olscheck.m -- SCRATCH / UNTRACKED.
% Does kappa_w*lambda_model actually equal the coefficient the WAGE-PHILLIPS ESTIMATOR would
% recover from model-generated data? The estimator (data/pac_blocks/estimate_wage_phillips.m)
% runs OLS of pi_w on [const, pi_w(-1), pi_c, pibar_au, u_hat, dln_prod]; lambda_model is only a
% BIVARIATE projection of pv_u_gap on u_gap. This script computes the exact population MULTIVARIATE
% regression on model-implied moments (MATCH6 shock set, H=800, REGIME=0 analytic T-matrix) at
% several kappa_w values, and reports the u_hat coefficient.
% Run: matlab -sd dynare -batch "q1_kappa_w_olscheck"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
diary('q1_kappa_w_olscheck_log.txt'); diary on;
clear oo_ M_ options_;
dynare au_pac.mod -DREGIME=0 nograph nolog

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
ikw=find(strcmp(M_.param_names,'kappa_w'),1); KW0=M_.params(ikw);
S=M_.Sigma_e; MATCH6={'eps_q','eps_q_m','eps_q_dw','eps_q_us','eps_i','eps_pi'};
rowf=@(v) find(strcmp(M_.endo_names,v),1); colf=@(s) find(strcmp(M_.exo_names,s),1);
HL=800;

REG = {'pi_w','pi_c','pibar_au','u_gap','dln_prod'};   % + own lag, handled separately
for i=1:numel(REG), assert(~isempty(rowf(REG{i})), 'missing %s', REG{i}); end
iy = rowf('pi_w');
ix = cellfun(rowf, REG);
SC = [1 1 1 100 1];   % u_gap is fraction class -> x100 to match the pp-class u_hat regressor

SETS = {MATCH6, [MATCH6 {'eps_w'}], [MATCH6 {'eps_w','eps_lambdaN'}]};
SETNM = {'MATCH6','MATCH6+eps_w','MATCH6+eps_w+eps_lambdaN'};
for iset = 1:numel(SETS)
if ~all(cellfun(@(s) ~isempty(colf(s)), SETS{iset})), fprintf('\n(skip %s -- shock absent)\n', SETNM{iset}); continue; end
SH = SETS{iset}; nsh = numel(SH);
fprintf('\n################ SHOCK SET: %s ################\n', SETNM{iset});
for kw = [KW0, 315.771717]
    M_.params(ikw)=kw;
    g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
              M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    T=-(g1(:,n+1:2*n)\g1(:,1:n)); R=-(g1(:,n+1:2*n)\g1(:,3*n+1:3*n+ne));

    % stack MA sequences: y=pi_w(t); X = [pi_w(t-1), pi_c, pibar_au, 100*u_gap, dln_prod]
    Y=[]; X=[];
    for m=1:nsh
        cj=colf(SH{m}); sj=sqrt(S(cj,cj));
        P=zeros(n,HL); x=R(:,cj)*sj; P(:,1)=x;
        for h=2:HL, x=T*x; P(:,h)=x; end
        y = P(iy,2:HL)';                        % t = 2..HL
        Xm = [P(iy,1:HL-1)', (P(ix(2:end),2:HL)'.*SC(2:end))];
        Y=[Y;y]; X=[X;Xm];  %#ok<AGROW>
    end
    keep = std(X,0,1) > 1e-14;
    b = (X(:,keep)'*X(:,keep)) \ (X(:,keep)'*Y);
    lbl = [{'pi_w(-1)'}, REG(2:end)];
    lbl = lbl(keep);
    r2 = 1 - sum((Y-X(:,keep)*b).^2)/sum(Y.^2);

    % bivariate lambda for reference
    Cpu=0;Vu=0;
    ipv=rowf('pv_u_gap'); iu=rowf('u_gap');
    for m=1:nsh
        cj=colf(SH{m}); sj=sqrt(S(cj,cj));
        x=R(:,cj)*sj; pu=zeros(HL,1); uu=zeros(HL,1); pu(1)=x(ipv); uu(1)=x(iu);
        for h=2:HL, x=T*x; pu(h)=x(ipv); uu(h)=x(iu); end
        Cpu=Cpu+pu'*uu; Vu=Vu+uu'*uu;
    end
    lam=Cpu/Vu;

    fprintf('\n===== kappa_w = %.6f =====\n', kw);
    fprintf('bivariate lambda(this set)=%.6f  ->  kappa_w*lambda = %.4f\n', lam, kw*lam);
    fprintf('POPULATION multivariate OLS of pi_w on the estimator regressors (MATCH6, H=800, no const needed):\n');
    for i=1:numel(b), fprintf('   %-12s %+10.4f\n', lbl{i}, b(i)); end
    fprintf('   R^2(uncentred) = %.4f\n', r2);
    ju = find(strcmp(lbl,'u_gap'));
    if ~isempty(ju)
        fprintf('   >>> implied ESTIMATOR-SPACE slack slope on pp u = %+.4f  (OLS anchor -0.3432; sample OLS -0.3220 se 0.1543)\n', b(ju));
    end
end
end
M_.params(ikw)=KW0;
fprintf('\n### DONE. au_pac.mod NOT modified.\n'); diary off;
