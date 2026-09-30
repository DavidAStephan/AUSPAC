% xmB_totperm_probe -- XM-B (2026-08-09) business-investment pass.
%
% check_bk_var's eps_tot_perm reversion leg moved from 0.025/0.275 = 9.1% of peak to
% 0.029/0.273 = 10.6%, tripping the gate's 10% threshold. The question the gate cannot
% answer: is the Q400 residual a SLOW-CONVERGING transient (the non-mining capital stock is
% the slowest state in the model, and XM-B3 gives a PERMANENT ToT shock a PERMANENT hold on
% the relative price of capital goods, hence on desired capital), or a permanent wedge?
%
% Trace to Q6000 and print the supply/demand legs so the answer is measured, not inferred.
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "xmB_totperm_probe"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr; ys = oo_.dr.ys;
yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1 = g1(:,1:n); J0 = g1(:,n+1:2*n); Jexo = g1(:,3*n+1:3*n+ne);
T = -(J0\Jm1); R = -(J0\Jexo);

H  = 6000;
jk = find(strcmp(M_.exo_names,'eps_tot_perm'),1);
Y  = zeros(n,H); Y(:,1) = R(:,jk)*10.0; for t=2:H, Y(:,t) = T*Y(:,t-1); end
gv = @(v) Y(find(strcmp(M_.endo_names,v),1),:)*100;

vars = {'yhat_au','yhat_nm','ln_QN_nm_cyc','ln_K_nm','ln_ib_level_nm','rp_k','uc_k_gap','rKB_hat','ib_hat','s_gap'};
qs   = [1 5 20 40 100 200 400 800 1600 3200 6000];

fprintf('\n=== eps_tot_perm (x10) traced to Q%d, REGIME=0 ===\n', H);
fprintf('%-16s', 'var'); for q = qs, fprintf('%10s', sprintf('Q%d',q)); end; fprintf('\n');
for i = 1:numel(vars)
    s = gv(vars{i});
    fprintf('%-16s', vars{i}); fprintf('%10.4f', s(qs)); fprintf('\n');
end

y = gv('yhat_au'); [pk,pq] = max(abs(y));
fprintf('\nyhat_au peak %+.4f @Q%d | Q400 %+.4f (%.1f%% of peak) | Q6000 %+.6f (%.2f%% of peak)\n', ...
        y(pq), pq, y(400), 100*abs(y(400))/pk, y(H), 100*abs(y(H))/pk);
% half-life of the post-Q400 tail
tail = abs(y(400:H)); hl = find(tail < tail(1)/2, 1);
if isempty(hl), fprintf('tail half-life: NOT reached within Q%d -> PERMANENT wedge\n', H);
else,           fprintf('tail half-life from Q400: %d quarters (%.1f yr) -> CONVERGING\n', hl, hl/4); end
