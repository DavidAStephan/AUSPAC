% Q2 sigma_q counterfactual, REGIME=0 (production VAR), EXACT backward state-space.
% Recipe copied verbatim from dynare/repin_irf.m (T=-(J0\Jm1), R=-(J0\Jexo)).
% NO tracked-file edits: M_.params is overridden in-memory only.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast

n=M_.endo_nbr; ne=M_.exo_nbr; ss=oo_.dr.ys;
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'q2_cf(R0) baseline');
ix = find(strcmp(M_.param_names,'sigma_q'),1);
fprintf('\n[q2] sigma_q param index %d, baseline value %.10g\n', ix, M_.params(ix));

row=@(v) find(strcmp(M_.endo_names,v),1); col=@(s) find(strcmp(M_.exo_names,s),1);
H=200;
vars = {'yhat_au','ln_Q','s_gap','u_gap','pi_au','piQ','pi_w','pi_c','i_10y','d2y_gap','wealth_gap','ln_c_level','yhat_nm'};
pctclass = {'pi_au','piQ','pi_w','pi_c','i_10y','u_meas_rep'};

cands = [0.0042 0.0050 0.0059 0.0065 0.0070 0.0083 0.00827053 0.0090];
out = struct();
for k=1:numel(cands)
    M_.params(ix)=cands(k);
    r = assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', sprintf('sq=%.6f',cands(k)), 'assert', false);
    g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
    T=-(J0\Jm1); R=-(J0\Jexo);
    ev = eig(T); me = max(abs(ev)); nexp = sum(abs(ev)>1+1e-6);
    fprintf('\n=== sigma_q = %.8f  | SSresid %.3g | max|eig(T)| = %.10f | #|eig|>1 = %d ===\n', ...
        cands(k), r, me, nexp);
    % 100bp eps_i = 0.25
    for j=1:numel(vars)
        v=vars{j}; rv=row(v); if isempty(rv), continue; end
        y=zeros(H,1); x=0.25*R(:,col('eps_i')); y(1)=x(rv);
        for h=2:H, x=T*x; y(h)=x(rv); end
        sc = 1; if ~any(strcmp(v,pctclass)), sc=100; end
        y=sc*y; [~,q]=max(abs(y));
        fprintf('  eps_i 100bp : %-12s peak %+9.4f @Q%d\n', v, y(q), q);
    end
    % 10% commodity and 1pp eps_g headline
    for sh = {'eps_pcom',10; 'eps_g',1.0}'
    end
    for pair = {{'eps_pcom',10,'yhat_au'},{'eps_pcom',10,'ln_Q'},{'eps_g',1.0,'yhat_au'},{'eps_q_us',0.01,'yhat_au'}}
        pr=pair{1}; s=pr{1}; tgt=pr{2}; v=pr{3}; rv=row(v);
        y=zeros(H,1); x=tgt*R(:,col(s)); y(1)=x(rv);
        for h=2:H, x=T*x; y(h)=x(rv); end
        y=100*y; [~,q]=max(abs(y));
        fprintf('  %-10s      : %-12s peak %+9.4f @Q%d\n', s, v, y(q), q);
    end
end
M_.params(ix)=0.0042;
fprintf('\n[q2] restored sigma_q=%.6g in memory. No file written.\n', M_.params(ix));
