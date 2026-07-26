% q1_kappa_w_band.m -- SCRATCH / UNTRACKED. Robustness band on the REGIME=0 realised slope
% and on the implied repin target: per-shock decomposition + leave-one-out over MATCH6.
% Same analytic backward T-matrix construction as q1_kappa_w_repin.m.
% Run: matlab -sd dynare -batch "q1_kappa_w_band"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
diary('q1_kappa_w_band_log.txt'); diary on;
clear oo_ M_ options_;
dynare au_pac.mod -DREGIME=0 nograph nolog

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
ikw=find(strcmp(M_.param_names,'kappa_w'),1); KW0=M_.params(ikw);
S=M_.Sigma_e; MATCH6={'eps_q','eps_q_m','eps_q_dw','eps_q_us','eps_i','eps_pi'};
rowf=@(v) find(strcmp(M_.endo_names,v),1); colf=@(s) find(strcmp(M_.exo_names,s),1);
ipv=rowf('pv_u_gap'); iu=rowf('u_gap'); HL=800; HP=200; TGT=34.32;
PINV={'yhat_au','ln_Q','s_gap','pi_au','pi_w','u_gap'}; PX=[1 1 1 0 0 1];

% ---------- per-shock + leave-one-out at BASELINE kappa_w ----------
fprintf('\n===== per-shock decomposition of lambda_model at kappa_w=%.4f (H=%d) =====\n', KW0, HL);
[Cj,Vj] = shockmoms(M_, ss, n, ne, ikw, KW0, S, MATCH6, HL, ipv, iu, rowf, colf);
lam_all = sum(Cj)/sum(Vj);
fprintf('  %-12s %12s %12s %12s %10s\n','shock','Cov_j','Var_j','lambda_j','Var share');
for m=1:6
    fprintf('  %-12s %12.4e %12.4e %12.6f %9.1f%%\n', MATCH6{m}, Cj(m), Vj(m), Cj(m)/Vj(m), 100*Vj(m)/sum(Vj));
end
fprintf('  %-12s %12.4e %12.4e %12.6f   -> kappa_w*lambda = %.4f\n','POOLED',sum(Cj),sum(Vj),lam_all,KW0*lam_all);

fprintf('\n  leave-one-out pooled lambda (baseline kappa_w):\n');
loo = nan(1,6);
for m=1:6
    k=setdiff(1:6,m); loo(m)=sum(Cj(k))/sum(Vj(k));
    fprintf('   drop %-12s lambda=%.6f  kappa_w*lambda=%.4f\n', MATCH6{m}, loo(m), KW0*loo(m));
end

% ---------- fixed points on the pooled set and on each LOO set ----------
fprintf('\n===== fixed points kw = 34.32/lambda_model(kw) on each shock set =====\n');
sets = [{1:6}, arrayfun(@(m) setdiff(1:6,m), 1:6, 'UniformOutput', false)];
names = [{'MATCH6 (pooled)'}, cellfun(@(s) ['drop ' s], MATCH6, 'UniformOutput', false)];
kwfp = nan(1,numel(sets));
for s = 1:numel(sets)
    kw = KW0;
    for it=1:15
        [Cs,Vs] = shockmoms(M_, ss, n, ne, ikw, kw, S, MATCH6(sets{s}), HL, ipv, iu, rowf, colf);
        kwn = TGT/(sum(Cs)/sum(Vs));
        if abs(kwn-kw) < 1e-7*max(1,abs(kw)), kw=kwn; break; end
        kw = kwn;
    end
    kwfp(s)=kw;
    fprintf('  %-22s kappa_w* = %10.4f   (%+6.2f%% vs 351.7)\n', names{s}, kw, 100*(kw-KW0)/KW0);
end
fprintf('\n  LOO band on kappa_w*: [%.4f , %.4f]  (pooled %.4f)\n', min(kwfp(2:end)), max(kwfp(2:end)), kwfp(1));

% ---------- pins across the band ----------
fprintf('\n===== pins at the band endpoints (100bp eps_i, H=200) =====\n');
grid = unique(round([KW0 kwfp(1) min(kwfp(2:end)) max(kwfp(2:end))]*1e4)/1e4);
fprintf('%-12s', 'kappa_w'); fprintf('%12s', PINV{:}); fprintf('\n');
for kw = grid
    p = pins_at(M_, ss, n, ne, ikw, kw, rowf, colf, PINV, PX, HP, S);
    fprintf('%-12.4f', kw); fprintf('%12.4f', p); fprintf('\n');
end
M_.params(ikw)=KW0;
fprintf('\n### DONE. au_pac.mod NOT modified.\n'); diary off;

% ================= local functions =================
function [T,R] = TR(M_, ss, n, ne, ikw, kw)
    M_.params(ikw)=kw;
    g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
              M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    T = -(g1(:,n+1:2*n)\g1(:,1:n));  R = -(g1(:,n+1:2*n)\g1(:,3*n+1:3*n+ne));
end
function [Cj,Vj] = shockmoms(M_, ss, n, ne, ikw, kw, S, shocks, HL, ipv, iu, rowf, colf) %#ok<INUSD>
    [T,R] = TR(M_, ss, n, ne, ikw, kw);
    Cj=zeros(1,numel(shocks)); Vj=Cj;
    for m=1:numel(shocks)
        cj=colf(shocks{m}); sj=sqrt(S(cj,cj));
        x=R(:,cj)*sj; pu=zeros(HL,1); uu=zeros(HL,1); pu(1)=x(ipv); uu(1)=x(iu);
        for h=2:HL, x=T*x; pu(h)=x(ipv); uu(h)=x(iu); end
        Cj(m)=pu'*uu; Vj(m)=uu'*uu;
    end
end
function p = pins_at(M_, ss, n, ne, ikw, kw, rowf, colf, PINV, PX, HP, S)
    [T,R]=TR(M_, ss, n, ne, ikw, kw);
    ci=colf('eps_i'); Y=zeros(n,HP); x=R(:,ci)*0.25; Y(:,1)=x;
    for h=2:HP, x=T*x; Y(:,h)=x; end
    p=nan(1,numel(PINV));
    for i=1:numel(PINV)
        v=Y(rowf(PINV{i}),:)'; if PX(i), v=100*v; end
        [~,q]=max(abs(v)); p(i)=v(q);
    end
end
